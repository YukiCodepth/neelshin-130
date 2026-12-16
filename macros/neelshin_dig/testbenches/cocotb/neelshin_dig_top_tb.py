# SPDX-FileCopyrightText: 2026 Aman Kumar
# SPDX-License-Identifier: Apache-2.0 WITH SHL-2.1
# Description: Closed-loop mixed-signal verification of NEELSHIN V1 digital core.

import os
from pathlib import Path
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge, ClockCycles, Timer
from cocotb_tools.runner import get_runner

sim      = os.getenv("SIM", "icarus")
pdk_root = os.getenv("PDK_ROOT", "/foss/pdks")
pdk      = os.getenv("PDK", "ihp-sg13g2")
scl      = os.getenv("SCL", "sg13g2_stdcell")
gl       = os.getenv("GL", "0").strip().lower() in ("1", "true", "yes", "on")
hdl_toplevel = "neelshin_dig_top"

MASK64 = (1 << 64) - 1

# -----------------------------------------------------------------------------
# Bit-exact Python reference model for Ascon-Hash and Ascon-128a (v1.2)
# -----------------------------------------------------------------------------
def _rotr(v, n):
    return ((v >> n) | ((v << (64 - n)) & MASK64)) & MASK64

def ascon_perm(s, rounds=12):
    s = list(s)
    for r in range(12 - rounds, 12):
        rc = ((15 - r) << 4) | r
        s[2] ^= rc
        s[0] ^= s[4]; s[4] ^= s[3]; s[2] ^= s[1]
        t = [(~s[i] & MASK64) & s[(i + 1) % 5] for i in range(5)]
        for i in range(5):
            s[i] ^= t[(i + 1) % 5]
        s[1] ^= s[0]; s[0] ^= s[4]; s[3] ^= s[2]; s[2] = (~s[2]) & MASK64
        s[0] ^= _rotr(s[0], 19) ^ _rotr(s[0], 28)
        s[1] ^= _rotr(s[1], 61) ^ _rotr(s[1], 39)
        s[2] ^= _rotr(s[2],  1) ^ _rotr(s[2],  6)
        s[3] ^= _rotr(s[3], 10) ^ _rotr(s[3], 17)
        s[4] ^= _rotr(s[4],  7) ^ _rotr(s[4], 41)
    return s

def ref_puf_kdf(sram_words):
    s = ascon_perm([0x00400C0000000000, 0, 0, 0, 0], 12)
    for i in range(0, 64, 4):
        blk = (sram_words[i] << 48) | (sram_words[i+1] << 32) | (sram_words[i+2] << 16) | sram_words[i+3]
        s[0] ^= blk
        s = ascon_perm(s, 12)
    s[0] ^= 0x8000000000000000
    s = ascon_perm(s, 12)
    k_hi = s[0]
    s = ascon_perm(s, 12)
    k_lo = s[0]
    return (k_hi << 64) | k_lo

def ref_ascon128a(key, nonce, ad, pt):
    k_hi, k_lo = (key >> 64) & MASK64, key & MASK64
    n_hi, n_lo = (nonce >> 64) & MASK64, nonce & MASK64
    p_hi, p_lo = (pt >> 64) & MASK64, pt & MASK64
    s = ascon_perm([0x80800C0800000000, k_hi, k_lo, n_hi, n_lo], 12)
    s[3] ^= k_hi; s[4] ^= k_lo
    s[0] ^= ad;   s[1] ^= 0x8000000000000000
    s = ascon_perm(s, 8)
    s[4] ^= 1
    c_hi = s[0] ^ p_hi; c_lo = s[1] ^ p_lo
    s[0] = c_hi; s[1] = c_lo
    s = ascon_perm(s, 8)
    s[0] ^= 0x8000000000000000
    s[2] ^= k_hi; s[3] ^= k_lo
    s = ascon_perm(s, 12)
    tag = s[3] ^ k_hi
    return (c_hi << 64) | c_lo, tag

# -----------------------------------------------------------------------------
# Physics-accurate behavioral models for SRAM-PUF, 2.4 GHz LC-DCO + TDC, ROSC
# -----------------------------------------------------------------------------
async def sram_puf_model(dut, mem):
    """Models synchronous RM_IHPSG13_1P_64x16_c2 SRAM with 1-cycle read latency."""
    dout = 0
    dut.sram_dout_i.value = 0
    while True:
        await RisingEdge(dut.clk_i)
        if str(dut.sram_men_o.value) == "1" and dut.sram_addr_o.value.is_resolvable:
            addr = int(dut.sram_addr_o.value)
            if str(dut.sram_wen_o.value) == "1" and dut.sram_din_o.value.is_resolvable:
                mem[addr] = int(dut.sram_din_o.value)
            elif str(dut.sram_ren_o.value) == "1":
                dout = mem[addr]
        dut.sram_dout_i.value = dout

async def rf_dco_tdc_model(dut, state_dict):
    """Models 2.4 GHz LC-DCO (/4 prescaler Gray counter) + 5-bit TDC sampled at 16 MHz."""
    phase_cnt = 0.0
    dut.dco_cnt_gray_i.value = 0
    dut.tdc_code_i.value = 0
    while True:
        await RisingEdge(dut.clk_i)
        if (
            str(dut.rf_dco_en_o.value) == "1"
            and dut.dco_pvt_o.value.is_resolvable
            and dut.dco_acq_o.value.is_resolvable
            and dut.dco_trk_o.value.is_resolvable
            and dut.dco_dith_o.value.is_resolvable
        ):
            pvt  = int(dut.dco_pvt_o.value)
            acq  = int(dut.dco_acq_o.value)
            trk  = int(dut.dco_trk_o.value)
            dith = int(dut.dco_dith_o.value)
            # Realistic 2.4 GHz LC-DCO tuning curve (covers 2240..2640 MHz)
            f_dco = (
                2240.0e6
                + pvt * 6.35e6
                + (acq - 32) * 0.50e6
                + (trk + dith - 128) * 12.5e3
            )
            state_dict["f_dco_hz"] = f_dco
            state_dict["f_history"].append(f_dco)
            phase_cnt += f_dco / (4.0 * 16.0e6)
            cnt_int = int(phase_cnt) & 0xFF
            frac = phase_cnt - int(phase_cnt)
            tdc = min(31, max(0, int(frac * 32.0)))
            gray = cnt_int ^ (cnt_int >> 1)
            dut.dco_cnt_gray_i.value = gray
            dut.tdc_code_i.value = tdc
        else:
            state_dict["f_dco_hz"] = 0.0

async def spi_xfer(dut, write, addr, data=0):
    frame = ((1 if write else 0) << 15) | ((addr & 0x7F) << 8) | (data & 0xFF)
    rx = 0
    dut.spi_cs_n_i.value = 0
    await ClockCycles(dut.clk_i, 4)
    for bit in range(15, -1, -1):
        dut.spi_mosi_i.value = (frame >> bit) & 1
        await ClockCycles(dut.clk_i, 3)
        dut.spi_sclk_i.value = 1
        await ClockCycles(dut.clk_i, 3)
        if bit <= 7:
            rx = (rx << 1) | int(dut.spi_miso_o.value)
        dut.spi_sclk_i.value = 0
        await ClockCycles(dut.clk_i, 3)
    await ClockCycles(dut.clk_i, 4)
    dut.spi_cs_n_i.value = 1
    await ClockCycles(dut.clk_i, 4)
    return rx

async def setup_dut(dut):
    # Deterministic chip-unique power-up SRAM-PUF fingerprint (64 x 16-bit)
    sram_init = [((i * 0x5A3D + 0xC1E7) ^ (i << 9)) & 0xFFFF for i in range(64)]
    sram_mem = list(sram_init)
    rf_state = {"f_dco_hz": 0.0, "f_history": []}

    cocotb.start_soon(Clock(dut.clk_i, 62.5, "ns").start())     # 16 MHz ref clock
    cocotb.start_soon(Clock(dut.clk_aon_i, 30518, "ns").start()) # 32.768 kHz AON clock
    cocotb.start_soon(Clock(dut.rosc_clk_i, 500, "ns").start())  # 2 MHz nominal temp ROSC

    dut.rst_n_i.value = 0
    dut.spi_sclk_i.value = 0
    dut.spi_cs_n_i.value = 1
    dut.spi_mosi_i.value = 0
    dut.ext_tamper_n_i.value = 1
    dut.dbg_in_i.value = 0
    dut.dco_cnt_gray_i.value = 0
    dut.tdc_code_i.value = 0
    dut.sram_dout_i.value = 0

    cocotb.start_soon(sram_puf_model(dut, sram_mem))
    cocotb.start_soon(rf_dco_tdc_model(dut, rf_state))

    await ClockCycles(dut.clk_i, 5)
    dut.rst_n_i.value = 1
    await ClockCycles(dut.clk_i, 5)
    return sram_init, sram_mem, rf_state

@cocotb.test()
async def test_neelshin_end_to_end(dut):
    """Full end-to-end silicon verification: PUF KDF -> SPI -> ADPLL Lock -> Ascon-128a -> BLE 5.1 CTE/AoD -> Tamper."""
    sram_init, sram_mem, rf_state = await setup_dut(dut)

    # 1. Verify SPI CHIP_ID readback
    chip_id = await spi_xfer(dut, write=False, addr=0x00)
    assert chip_id == 0xA1, f"CHIP_ID mismatch: expected 0xA1, got 0x{chip_id:02X}"
    cocotb.log.info(f"[PASS] SPI CHIP_ID = 0x{chip_id:02X}")

    # 2. Wait for Cold-Boot SRAM-PUF Ascon-Hash root key derivation
    for _ in range(100):
        status = await spi_xfer(dut, write=False, addr=0x10)
        if status & 0x04:
            break
    assert (status & 0x04), "PUF_READY never asserted!"
    exp_key = ref_puf_kdf(sram_init)
    if not gl:
        rtl_key = int(dut.puf_root_key.value)
        assert rtl_key == exp_key, f"PUF key mismatch!\nRTL: 0x{rtl_key:032X}\nREF: 0x{exp_key:032X}"
        cocotb.log.info(f"[PASS] SRAM-PUF 128-bit Root Key bit-exact: 0x{rtl_key:032X}")

    # 3. Configure BLE Ch 37 (2402 MHz), CTE enabled (16 us, 1 us AoD slots, 4 antennas), ADPLL tuned for 12.5 kHz/LSB
    await spi_xfer(dut, write=True, addr=0x02, data=37)    # BLE_CH = 37 (2402 MHz)
    await spi_xfer(dut, write=True, addr=0x03, data=0xC3)  # CTE_CFG: 4 ants, 1 us slot, 3*8=24 us CTE
    await spi_xfer(dut, write=True, addr=0x04, data=0x4B)  # ADPLL_CTRL: lf_shift=4, dith=1, two_pt=1, pll_en=1
    await spi_xfer(dut, write=True, addr=0x05, data=0x30)  # ADPLL_KP
    await spi_xfer(dut, write=True, addr=0x06, data=0x08)  # ADPLL_KI
    await spi_xfer(dut, write=True, addr=0x0A, data=0xA0)  # DCO_K_MOD = 160 -> +/-250 kHz exact
    await spi_xfer(dut, write=True, addr=0x01, data=0x24)  # SYS_CTRL: PA_PWR=1, PHY=1M, CTE_EN=1

    # 4. Trigger authenticated BLE 5.1 + CTE packet transmission
    await spi_xfer(dut, write=True, addr=0x14, data=0x01)

    # Wait for ADPLL lock & TX active
    saw_lock = False
    saw_tx = False
    ant_patterns = set()
    cte_freqs = []

    for cyc in range(12000):
        await RisingEdge(dut.clk_i)
        if int(dut.pll_lock_o.value):
            saw_lock = True
        if int(dut.tx_active_o.value):
            saw_tx = True
        ant_patterns.add(int(dut.ant_sw_o.value))
        if not gl and int(dut.cte_active.value):
            cte_freqs.append(rf_state["f_dco_hz"])
        if saw_tx and int(dut.tx_active_o.value) == 0:
            break

    assert saw_lock, "ADPLL failed to lock on BLE Ch 37 (2402 MHz)!"
    assert saw_tx, "TX_ACTIVE never asserted!"
    assert ant_patterns == {1, 2, 4, 8}, f"AoD 4-pin antenna switch incomplete: {ant_patterns}"

    # Verify Ascon-128a hardware ciphertext & authentication tag against exact Python reference
    if not gl:
        rtl_ct  = int(dut.ascon_ct.value)
        rtl_tag = int(dut.ascon_tag.value)
        ref_ct, ref_tag = ref_ascon128a(
            exp_key,
            int(dut.aead_nonce.value),
            int(dut.aead_ad.value),
            int(dut.u_ascon.pt_lat.value),
        )
        assert rtl_ct == ref_ct, f"Ascon-128a CT mismatch!\nRTL: 0x{rtl_ct:032X}\nREF: 0x{ref_ct:032X}"
        assert rtl_tag == ref_tag, f"Ascon-128a TAG mismatch!\nRTL: 0x{rtl_tag:016X}\nREF: 0x{ref_tag:016X}"
        cocotb.log.info(f"[PASS] Ascon-128a CT & 64-bit Tag bit-exact (TAG=0x{rtl_tag:016X})")

    # Verify CTE carrier frequency is centered at 2402.25 MHz (+250 kHz BLE 5.1 spec)
    if cte_freqs:
        avg_cte_mhz = sum(cte_freqs[len(cte_freqs)//4:]) / len(cte_freqs[len(cte_freqs)//4:]) / 1e6
        err_khz = (avg_cte_mhz - 2402.25) * 1e3
        cocotb.log.info(f"[PASS] BLE 5.1 CTE Carrier = {avg_cte_mhz:.4f} MHz (err = {err_khz:+.1f} kHz), AoD switches={sorted(ant_patterns)}")
        assert abs(err_khz) < 35.0, f"CTE carrier offset too large: {err_khz:.1f} kHz"

    # 5. Verify SRAM ring-buffer telemetry log was written after TX
    await ClockCycles(dut.clk_i, 10)
    assert sram_mem[0] != sram_init[0], "SRAM telemetry ring buffer entry 0 was not updated after TX!"
    cocotb.log.info(f"[PASS] Telemetry logged to SRAM[0] = 0x{sram_mem[0]:04X}")

    # 6. Verify Cold-Chain / Physical Tamper Latch & Clear (EXT_TAMPER_N low -> IRQ_ALARM high)
    dut.ext_tamper_n_i.value = 0
    await ClockCycles(dut.clk_i, 6)
    dut.ext_tamper_n_i.value = 1
    await ClockCycles(dut.clk_i, 4)
    assert int(dut.irq_alarm_o.value) == 1, "IRQ_ALARM did not assert on EXT_TAMPER_N!"
    status = await spi_xfer(dut, write=False, addr=0x10)
    assert (status & 0x08), f"TAMPER_LATCH bit not set in STATUS (0x{status:02X})"

    # Clear tamper with magic byte 0xA5
    await spi_xfer(dut, write=True, addr=0x15, data=0xA5)
    await ClockCycles(dut.clk_i, 4)
    assert int(dut.irq_alarm_o.value) == 0, "IRQ_ALARM failed to clear after TAMPER_CLR=0xA5!"
    cocotb.log.info("[PASS] Physical Tamper Latch -> IRQ_ALARM -> Magic Clear verified.")


def neelshin_dig_top_runner():
    proj_path = Path(__file__).resolve().parent
    sources = []
    includes = [proj_path / "../../rtl/"]

    if gl:
        sources.append(Path(pdk_root) / pdk / "libs.ref" / scl / "verilog" / f"{scl}.v")
        sources.append(Path(pdk_root) / pdk / "libs.ref" / scl / "verilog" / "sg13g2_udp.v")
        sources.append(proj_path / f"../../final/nl/{hdl_toplevel}.nl.v")
    else:
        for f in [
            "constants.sv",
            "neelshin_spi_regs.sv",
            "neelshin_ascon.sv",
            "neelshin_ble_mac.sv",
            "neelshin_aon_puf.sv",
            "neelshin_gfsk_cte.sv",
            "neelshin_adpll.sv",
            "neelshin_dig_top.sv",
        ]:
            sources.append(proj_path / f"../../rtl/{f}")

    build_args = ["-DSIM", "-gno-specify"] if sim == "icarus" else ["--timing", "--trace", "--trace-fst", "--trace-structs"]

    runner = get_runner(sim)
    runner.build(
        sources=sources,
        hdl_toplevel=hdl_toplevel,
        always=True,
        includes=includes,
        build_args=build_args,
        waves=True,
        timescale=("1ns", "1ps"),
    )
    runner.test(
        hdl_toplevel=hdl_toplevel,
        test_module="neelshin_dig_top_tb",
        waves=True,
    )

if __name__ == "__main__":
    neelshin_dig_top_runner()
