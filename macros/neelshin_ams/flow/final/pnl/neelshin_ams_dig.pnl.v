module neelshin_ams_dig (ams_rosc_en_i,
    ams_tdc_en_i,
    clk_div4_i,
    clk_ref_i,
    rosc_clk_o,
    rosc_raw_i,
    rst_n_i,
    VDD,
    VSS,
    dco_cnt_gray_o,
    tdc_code_o);
 input ams_rosc_en_i;
 input ams_tdc_en_i;
 input clk_div4_i;
 input clk_ref_i;
 output rosc_clk_o;
 input rosc_raw_i;
 input rst_n_i;
 inout VDD;
 inout VSS;
 output [7:0] dco_cnt_gray_o;
 output [4:0] tdc_code_o;

 wire _000_;
 wire _001_;
 wire _002_;
 wire _003_;
 wire _004_;
 wire _005_;
 wire _006_;
 wire _007_;
 wire _008_;
 wire _009_;
 wire _010_;
 wire _011_;
 wire _012_;
 wire _013_;
 wire _014_;
 wire _015_;
 wire _016_;
 wire _017_;
 wire _018_;
 wire _019_;
 wire _020_;
 wire _021_;
 wire _022_;
 wire _023_;
 wire _024_;
 wire _025_;
 wire _026_;
 wire _027_;
 wire _028_;
 wire _029_;
 wire _030_;
 wire _031_;
 wire _032_;
 wire _033_;
 wire _034_;
 wire _035_;
 wire _036_;
 wire _037_;
 wire _038_;
 wire _039_;
 wire _040_;
 wire _041_;
 wire _042_;
 wire _043_;
 wire _044_;
 wire _045_;
 wire _046_;
 wire _047_;
 wire _048_;
 wire _049_;
 wire _050_;
 wire _051_;
 wire _052_;
 wire _053_;
 wire _054_;
 wire _055_;
 wire _056_;
 wire _057_;
 wire _058_;
 wire _059_;
 wire _060_;
 wire _061_;
 wire _062_;
 wire _063_;
 wire _064_;
 wire _065_;
 wire _066_;
 wire _067_;
 wire _068_;
 wire _069_;
 wire _070_;
 wire _071_;
 wire _072_;
 wire _073_;
 wire _074_;
 wire _075_;
 wire _076_;
 wire _077_;
 wire _078_;
 wire _079_;
 wire _080_;
 wire _081_;
 wire _082_;
 wire _083_;
 wire _084_;
 wire _085_;
 wire _086_;
 wire _087_;
 wire _088_;
 wire _089_;
 wire _090_;
 wire _091_;
 wire _092_;
 wire _093_;
 wire _094_;
 wire _095_;
 wire _096_;
 wire _097_;
 wire _098_;
 wire _099_;
 wire _100_;
 wire _101_;
 wire _102_;
 wire _103_;
 wire _104_;
 wire _105_;
 wire _106_;
 wire _107_;
 wire _108_;
 wire _109_;
 wire _110_;
 wire _111_;
 wire _112_;
 wire _113_;
 wire _114_;
 wire _115_;
 wire _116_;
 wire _117_;
 wire _118_;
 wire _119_;
 wire _120_;
 wire _121_;
 wire _122_;
 wire _123_;
 wire _124_;
 wire _125_;
 wire _126_;
 wire _127_;
 wire _128_;
 wire _129_;
 wire _130_;
 wire _131_;
 wire _132_;
 wire _133_;
 wire _134_;
 wire _135_;
 wire _136_;
 wire _137_;
 wire _138_;
 wire _139_;
 wire _140_;
 wire _141_;
 wire _142_;
 wire _143_;
 wire _144_;
 wire _145_;
 wire _146_;
 wire _147_;
 wire _148_;
 wire _149_;
 wire _150_;
 wire _151_;
 wire _152_;
 wire _153_;
 wire _154_;
 wire _155_;
 wire _156_;
 wire _157_;
 wire _158_;
 wire _159_;
 wire _160_;
 wire _161_;
 wire _162_;
 wire _163_;
 wire _164_;
 wire _165_;
 wire _166_;
 wire _167_;
 wire _168_;
 wire _169_;
 wire _170_;
 wire _171_;
 wire _172_;
 wire _173_;
 wire _174_;
 wire _175_;
 wire _176_;
 wire _177_;
 wire _178_;
 wire _179_;
 wire _180_;
 wire _181_;
 wire _182_;
 wire _183_;
 wire _184_;
 wire _185_;
 wire _186_;
 wire _187_;
 wire _188_;
 wire _189_;
 wire _190_;
 wire _191_;
 wire _192_;
 wire _193_;
 wire _194_;
 wire _195_;
 wire _196_;
 wire _197_;
 wire _198_;
 wire _199_;
 wire _200_;
 wire _201_;
 wire _202_;
 wire _203_;
 wire _204_;
 wire net1;
 wire net2;
 wire \cnt_bin[0] ;
 wire \cnt_bin[1] ;
 wire \cnt_bin[2] ;
 wire \cnt_bin[3] ;
 wire \cnt_bin[4] ;
 wire \cnt_bin[5] ;
 wire \cnt_bin[6] ;
 wire \cnt_bin[7] ;
 wire net4;
 wire net5;
 wire net6;
 wire net7;
 wire net8;
 wire net9;
 wire net10;
 wire net11;
 wire net12;
 wire \rosc_div[0] ;
 wire \rosc_div[1] ;
 wire net3;
 wire net13;
 wire net14;
 wire net15;
 wire net16;
 wire net17;
 wire \tdc_m[0] ;
 wire \tdc_m[31] ;
 wire \tdc_q[10] ;
 wire \tdc_q[11] ;
 wire \tdc_q[12] ;
 wire \tdc_q[13] ;
 wire \tdc_q[14] ;
 wire \tdc_q[15] ;
 wire \tdc_q[16] ;
 wire \tdc_q[17] ;
 wire \tdc_q[18] ;
 wire \tdc_q[19] ;
 wire \tdc_q[1] ;
 wire \tdc_q[20] ;
 wire \tdc_q[21] ;
 wire \tdc_q[22] ;
 wire \tdc_q[23] ;
 wire \tdc_q[24] ;
 wire \tdc_q[25] ;
 wire \tdc_q[26] ;
 wire \tdc_q[27] ;
 wire \tdc_q[28] ;
 wire \tdc_q[29] ;
 wire \tdc_q[2] ;
 wire \tdc_q[30] ;
 wire \tdc_q[3] ;
 wire \tdc_q[4] ;
 wire \tdc_q[5] ;
 wire \tdc_q[6] ;
 wire \tdc_q[7] ;
 wire \tdc_q[8] ;
 wire \tdc_q[9] ;
 wire \tdc_tap[0] ;
 wire \tdc_tap[10] ;
 wire \tdc_tap[11] ;
 wire \tdc_tap[12] ;
 wire \tdc_tap[13] ;
 wire \tdc_tap[14] ;
 wire \tdc_tap[15] ;
 wire \tdc_tap[16] ;
 wire \tdc_tap[17] ;
 wire \tdc_tap[18] ;
 wire \tdc_tap[19] ;
 wire \tdc_tap[1] ;
 wire \tdc_tap[20] ;
 wire \tdc_tap[21] ;
 wire \tdc_tap[22] ;
 wire \tdc_tap[23] ;
 wire \tdc_tap[24] ;
 wire \tdc_tap[25] ;
 wire \tdc_tap[26] ;
 wire \tdc_tap[27] ;
 wire \tdc_tap[28] ;
 wire \tdc_tap[29] ;
 wire \tdc_tap[2] ;
 wire \tdc_tap[30] ;
 wire \tdc_tap[31] ;
 wire \tdc_tap[3] ;
 wire \tdc_tap[4] ;
 wire \tdc_tap[5] ;
 wire \tdc_tap[6] ;
 wire \tdc_tap[7] ;
 wire \tdc_tap[8] ;
 wire \tdc_tap[9] ;
 wire net18;
 wire net19;
 wire net20;
 wire net21;
 wire net22;
 wire net23;
 wire net24;
 wire net25;
 wire net26;
 wire net27;
 wire net28;
 wire net29;
 wire net30;
 wire clk_div4_i_regs;
 wire clknet_0_clk_div4_i;
 wire clknet_1_0__leaf_clk_div4_i;
 wire clknet_0_clk_div4_i_regs;
 wire clknet_2_0__leaf_clk_div4_i_regs;
 wire clknet_2_1__leaf_clk_div4_i_regs;
 wire clknet_2_2__leaf_clk_div4_i_regs;
 wire clknet_2_3__leaf_clk_div4_i_regs;
 wire clknet_0_clk_ref_i;
 wire clknet_3_0__leaf_clk_ref_i;
 wire clknet_3_1__leaf_clk_ref_i;
 wire clknet_3_2__leaf_clk_ref_i;
 wire clknet_3_3__leaf_clk_ref_i;
 wire clknet_3_4__leaf_clk_ref_i;
 wire clknet_3_5__leaf_clk_ref_i;
 wire clknet_3_6__leaf_clk_ref_i;
 wire clknet_3_7__leaf_clk_ref_i;
 wire clknet_0_rosc_raw_i;
 wire clknet_1_0__leaf_rosc_raw_i;
 wire clknet_1_1__leaf_rosc_raw_i;
 wire delaynet_0_clk_div4;
 wire delaynet_1_clk_div4;
 wire delaynet_2_clk_div4;
 wire delaynet_3_clk_div4;
 wire net31;
 wire net32;
 wire net33;
 wire net34;
 wire net35;

 sg13g2_decap_8 FILLER_0_0 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_2 FILLER_0_101 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_0_108 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_0_115 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_0_122 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_0_129 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_0_136 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_0_14 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_0_143 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_4 FILLER_0_150 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_2 FILLER_0_154 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_0_21 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_0_28 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_0_35 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_0_69 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_0_7 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_0_76 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_0_83 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_0_90 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_4 FILLER_0_97 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_2 FILLER_10_102 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_10_116 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_10_126 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_10_133 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_2 FILLER_10_140 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_10_142 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_10_147 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_2 FILLER_10_154 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_4 FILLER_10_28 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_10_57 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_10_64 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_10_70 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_2 FILLER_10_77 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_10_79 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_10_84 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_10_91 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_4 FILLER_10_98 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_4 FILLER_11_103 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_11_119 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_4 FILLER_11_12 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_11_126 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_11_139 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_4 FILLER_11_29 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_2 FILLER_11_4 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_11_6 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_2 FILLER_11_60 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_11_62 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_2 FILLER_11_68 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_4 FILLER_11_75 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_2 FILLER_11_94 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_12_101 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_12_107 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_4 FILLER_12_114 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_2 FILLER_12_118 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_2 FILLER_12_129 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_4 FILLER_12_139 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_12_22 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_2 FILLER_12_5 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_4 FILLER_12_59 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_12_63 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_12_72 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_12_79 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_4 FILLER_12_86 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_2 FILLER_12_90 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_4 FILLER_13_103 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_13_111 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_13_126 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_13_133 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_4 FILLER_13_140 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_13_144 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_4 FILLER_13_150 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_2 FILLER_13_154 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_13_28 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_13_35 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_2 FILLER_13_42 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_13_44 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_4 FILLER_13_70 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_13_74 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_13_96 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_14_118 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_14_125 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_4 FILLER_14_132 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_2 FILLER_14_136 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_14_149 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_4 FILLER_14_67 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_14_76 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_14_81 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_4 FILLER_14_88 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_14_92 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_2 FILLER_15_0 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_15_11 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_15_111 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_15_121 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_2 FILLER_15_127 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_15_134 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_15_145 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_15_18 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_15_2 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_2 FILLER_15_28 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_15_30 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_15_58 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_15_65 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_15_71 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_15_78 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_15_85 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_4 FILLER_15_92 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_4 FILLER_16_0 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_16_105 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_16_112 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_4 FILLER_16_119 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_2 FILLER_16_127 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_16_129 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_16_13 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_2 FILLER_16_20 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_16_22 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_4 FILLER_16_27 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_2 FILLER_16_65 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_16_73 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_16_85 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_2 FILLER_16_92 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_16_94 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_2 FILLER_17_0 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_17_100 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_17_107 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_17_11 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_17_114 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_17_121 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_17_128 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_17_135 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_17_142 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_17_149 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_2 FILLER_17_18 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_17_2 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_2 FILLER_17_29 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_2 FILLER_17_58 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_17_60 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_17_71 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_4 FILLER_17_78 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_17_82 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_17_87 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_17_93 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_18_103 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_4 FILLER_18_110 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_2 FILLER_18_114 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_18_143 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_4 FILLER_18_150 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_2 FILLER_18_154 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_18_32 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_4 FILLER_18_39 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_2 FILLER_18_77 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_4 FILLER_18_93 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_2 FILLER_18_97 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_2 FILLER_19_0 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_19_10 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_19_104 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_2 FILLER_19_111 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_19_122 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_4 FILLER_19_129 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_4 FILLER_19_138 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_19_15 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_4 FILLER_19_22 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_19_26 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_4 FILLER_19_31 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_2 FILLER_19_73 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_19_75 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_19_80 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_19_87 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_4 FILLER_19_94 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_19_98 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_1_0 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_2 FILLER_1_117 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_1_14 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_1_146 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_2 FILLER_1_153 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_1_155 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_1_21 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_1_28 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_1_35 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_2 FILLER_1_41 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_1_47 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_1_54 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_1_61 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_1_68 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_1_7 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_2 FILLER_1_73 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_1_75 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_20_101 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_20_106 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_4 FILLER_20_11 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_20_116 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_20_127 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_2 FILLER_20_134 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_2 FILLER_20_148 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_20_150 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_4 FILLER_20_20 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_20_4 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_20_60 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_20_72 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_20_77 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_20_84 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_2 FILLER_20_91 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_4 FILLER_20_97 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_4 FILLER_21_0 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_21_102 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_21_108 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_21_114 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_21_121 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_2 FILLER_21_128 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_21_135 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_4 FILLER_21_142 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_21_15 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_4 FILLER_21_151 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_21_155 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_4 FILLER_21_70 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_21_78 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_4 FILLER_21_89 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_21_93 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_4 FILLER_21_98 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_22_100 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_22_107 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_22_114 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_4 FILLER_22_151 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_22_155 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_4 FILLER_22_27 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_22_40 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_22_68 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_4 FILLER_22_89 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_2 FILLER_22_93 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_4 FILLER_23_0 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_23_104 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_4 FILLER_23_111 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_2 FILLER_23_124 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_2 FILLER_23_153 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_23_155 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_23_35 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_23_45 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_23_73 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_23_80 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_23_90 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_23_97 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_2 FILLER_24_0 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_24_104 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_2 FILLER_24_111 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_2 FILLER_24_118 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_24_130 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_24_28 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_24_35 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_24_42 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_4 FILLER_24_47 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_24_55 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_24_62 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_24_69 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_24_76 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_4 FILLER_24_83 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_2 FILLER_24_87 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_4 FILLER_24_94 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_24_98 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_25_0 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_4 FILLER_25_104 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_25_117 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_25_124 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_4 FILLER_25_14 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_2 FILLER_25_18 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_25_52 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_25_7 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_25_80 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_25_91 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_2 FILLER_26_0 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_26_104 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_26_115 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_4 FILLER_26_19 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_26_2 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_4 FILLER_26_84 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_26_88 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_2 FILLER_27_0 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_2 FILLER_27_11 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_4 FILLER_27_116 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_2 FILLER_27_120 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_27_13 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_2 FILLER_27_153 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_27_155 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_27_2 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_27_49 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_4 FILLER_27_78 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_4 FILLER_28_130 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_2 FILLER_28_134 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_2 FILLER_28_140 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_4 FILLER_28_152 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_4 FILLER_28_27 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_28_47 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_2 FILLER_28_54 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_28_56 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_2 FILLER_28_61 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_29_126 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_2 FILLER_29_36 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_29_38 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_29_4 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_4 FILLER_29_66 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_2 FILLER_29_70 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_29_76 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_29_87 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_29_93 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_2_0 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_2_136 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_2_14 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_2_143 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_4 FILLER_2_150 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_2 FILLER_2_154 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_2_30 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_2_35 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_2_42 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_2 FILLER_2_49 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_2_51 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_2_57 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_2 FILLER_2_62 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_2_7 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_30_145 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_4 FILLER_30_152 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_4 FILLER_30_27 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_2 FILLER_30_89 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_31_106 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_31_111 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_4 FILLER_31_118 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_31_122 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_31_127 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_2 FILLER_31_134 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_31_136 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_2 FILLER_31_140 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_31_142 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_31_15 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_31_151 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_31_22 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_31_27 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_31_34 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_31_39 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_31_4 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_31_46 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_4 FILLER_31_51 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_2 FILLER_31_88 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_2 FILLER_31_9 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_31_90 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_31_99 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_3_0 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_3_138 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_3_14 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_3_145 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_4 FILLER_3_152 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_3_21 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_3_28 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_2 FILLER_3_56 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_3_7 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_3_85 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_4_0 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_4 FILLER_4_105 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_4_118 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_4_123 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_4_14 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_4 FILLER_4_151 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_4_155 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_2 FILLER_4_30 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_4_32 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_4 FILLER_4_60 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_2 FILLER_4_64 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_4_7 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_4_91 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_4_98 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_5_0 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_5_106 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_5_113 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_5_120 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_2 FILLER_5_126 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_4 FILLER_5_14 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_5_155 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_2 FILLER_5_18 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_2 FILLER_5_29 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_5_31 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_5_59 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_5_66 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_5_7 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_5_73 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_5_78 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_5_85 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_5_92 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_5_99 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_6_107 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_4 FILLER_6_114 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_2 FILLER_6_118 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_2 FILLER_6_124 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_6_126 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_6_132 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_6_139 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_6_146 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_2 FILLER_6_153 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_6_155 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_4 FILLER_6_28 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_2 FILLER_6_32 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_4 FILLER_6_77 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_2 FILLER_7_0 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_7_122 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_4 FILLER_7_127 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_4 FILLER_7_16 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_7_20 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_4 FILLER_7_30 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_4 FILLER_7_61 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_7_65 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_2 FILLER_7_81 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_7_9 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_7_99 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_8_0 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_2 FILLER_8_100 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_8_102 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_8_111 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_2 FILLER_8_118 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_8_120 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_4 FILLER_8_125 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_8_14 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_2 FILLER_8_30 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_8_32 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_8_60 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_8_67 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_8_7 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_8_79 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_8_86 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_8_93 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_2 FILLER_9_0 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_9_102 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_9_109 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_4 FILLER_9_11 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_9_116 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_4 FILLER_9_123 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_2 FILLER_9_127 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_4 FILLER_9_19 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_9_2 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_1 FILLER_9_23 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_9_33 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_9_40 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_9_47 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_4 FILLER_9_54 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_fill_2 FILLER_9_58 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_9_67 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_9_74 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_9_81 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_9_88 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_decap_8 FILLER_9_95 (.VDD(VDD),
    .VSS(VSS));
 sg13g2_inv_1 _205_ (.VDD(VDD),
    .Y(_198_),
    .A(\cnt_bin[0] ),
    .VSS(VSS));
 sg13g2_inv_1 _206_ (.VDD(VDD),
    .Y(_042_),
    .A(\cnt_bin[3] ),
    .VSS(VSS));
 sg13g2_a21o_1 _207_ (.A2(net34),
    .A1(\cnt_bin[0] ),
    .B1(\cnt_bin[2] ),
    .X(_048_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_a221oi_1 _208_ (.VDD(VDD),
    .VSS(VSS),
    .B2(_108_),
    .C1(_120_),
    .B1(_118_),
    .A1(_111_),
    .Y(_121_),
    .A2(_116_));
 sg13g2_a21o_1 _209_ (.A2(\tdc_q[10] ),
    .A1(\tdc_q[9] ),
    .B1(\tdc_q[11] ),
    .X(_122_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_or2_1 _210_ (.VSS(VSS),
    .VDD(VDD),
    .X(_123_),
    .B(\tdc_q[10] ),
    .A(\tdc_q[9] ));
 sg13g2_nand4_1 _211_ (.B(_119_),
    .C(_122_),
    .A(_112_),
    .Y(_124_),
    .VDD(VDD),
    .VSS(VSS),
    .D(_123_));
 sg13g2_nand2_1 _212_ (.Y(_125_),
    .A(\tdc_q[7] ),
    .B(\tdc_q[8] ),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_nand2b_1 _213_ (.Y(_126_),
    .B(_125_),
    .A_N(\tdc_q[9] ),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_nand2_1 _214_ (.Y(_127_),
    .A(\tdc_q[8] ),
    .B(_123_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_nor2_1 _215_ (.A(\tdc_q[7] ),
    .B(\tdc_q[8] ),
    .Y(_128_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_a21oi_1 _216_ (.VSS(VSS),
    .VDD(VDD),
    .A1(\tdc_q[9] ),
    .A2(\tdc_q[10] ),
    .Y(_129_),
    .B1(_128_));
 sg13g2_nand3_1 _217_ (.B(_127_),
    .C(_129_),
    .A(_126_),
    .Y(_130_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_and2_1 _218_ (.A(net31),
    .B(_048_),
    .X(_199_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_nand2_1 _219_ (.Y(_131_),
    .A(_124_),
    .B(_130_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_and2_1 _220_ (.A(\tdc_q[5] ),
    .B(\tdc_q[6] ),
    .X(_132_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_nor2_1 _221_ (.A(\tdc_q[7] ),
    .B(_132_),
    .Y(_133_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_nor2_1 _222_ (.A(\tdc_q[5] ),
    .B(\tdc_q[6] ),
    .Y(_134_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_nor2b_1 _223_ (.A(_134_),
    .B_N(\tdc_q[4] ),
    .Y(_135_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_and2_1 _224_ (.A(_133_),
    .B(_135_),
    .X(_136_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_o21ai_1 _225_ (.B1(\tdc_q[6] ),
    .VDD(VDD),
    .Y(_137_),
    .VSS(VSS),
    .A1(\tdc_q[7] ),
    .A2(\tdc_q[8] ));
 sg13g2_nor2_1 _226_ (.A(_126_),
    .B(_137_),
    .Y(_138_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_nor2_1 _227_ (.A(_122_),
    .B(_127_),
    .Y(_139_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_nor3_1 _228_ (.A(_136_),
    .B(_138_),
    .C(_139_),
    .Y(_140_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_and2_1 _229_ (.A(net27),
    .B(\tdc_tap[25] ),
    .X(_027_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_o21ai_1 _230_ (.B1(_140_),
    .VDD(VDD),
    .Y(_141_),
    .VSS(VSS),
    .A1(_121_),
    .A2(_131_));
 sg13g2_a21oi_1 _231_ (.VSS(VSS),
    .VDD(VDD),
    .A1(\tdc_q[2] ),
    .A2(\tdc_q[1] ),
    .Y(_142_),
    .B1(\tdc_q[3] ));
 sg13g2_nor2_1 _232_ (.A(\tdc_q[3] ),
    .B(\tdc_q[4] ),
    .Y(_143_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_o21ai_1 _233_ (.B1(\tdc_q[2] ),
    .VDD(VDD),
    .Y(_144_),
    .VSS(VSS),
    .A1(\tdc_q[3] ),
    .A2(\tdc_q[4] ));
 sg13g2_nand2_1 _234_ (.Y(_145_),
    .A(\tdc_q[3] ),
    .B(\tdc_q[4] ),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_nand2_1 _235_ (.Y(_146_),
    .A(_144_),
    .B(_145_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_nor3_1 _236_ (.A(_050_),
    .B(_142_),
    .C(_146_),
    .Y(_147_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_a21oi_1 _237_ (.VSS(VSS),
    .VDD(VDD),
    .A1(\tdc_q[3] ),
    .A2(\tdc_q[4] ),
    .Y(_148_),
    .B1(\tdc_q[5] ));
 sg13g2_nor4_1 _238_ (.A(_132_),
    .B(_135_),
    .C(_143_),
    .D(_148_),
    .Y(_149_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_nand2_1 _239_ (.Y(_150_),
    .A(_125_),
    .B(_137_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_xor2_1 _240_ (.B(net35),
    .A(\cnt_bin[2] ),
    .X(_001_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_nor3_1 _241_ (.A(_133_),
    .B(_134_),
    .C(_150_),
    .Y(_151_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_nor3_1 _242_ (.A(_147_),
    .B(_149_),
    .C(_151_),
    .Y(_152_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_nor2b_1 _243_ (.A(_144_),
    .B_N(_148_),
    .Y(_153_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_a221oi_1 _244_ (.VDD(VDD),
    .VSS(VSS),
    .B2(_141_),
    .C1(_153_),
    .B1(_152_),
    .A1(\tdc_m[0] ),
    .Y(_154_),
    .A2(_142_));
 sg13g2_a21oi_1 _245_ (.VSS(VSS),
    .VDD(VDD),
    .A1(\tdc_m[0] ),
    .A2(_050_),
    .Y(net13),
    .B1(_154_));
 sg13g2_or2_1 _246_ (.VSS(VSS),
    .VDD(VDD),
    .X(_155_),
    .B(_153_),
    .A(_147_));
 sg13g2_nor2_1 _247_ (.A(_136_),
    .B(_149_),
    .Y(_156_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_o21ai_1 _248_ (.B1(_130_),
    .VDD(VDD),
    .Y(_157_),
    .VSS(VSS),
    .A1(_122_),
    .A2(_127_));
 sg13g2_a21oi_1 _249_ (.VSS(VSS),
    .VDD(VDD),
    .A1(_111_),
    .A2(_116_),
    .Y(_158_),
    .B1(_115_));
 sg13g2_a21oi_1 _250_ (.VSS(VSS),
    .VDD(VDD),
    .A1(_053_),
    .A2(_055_),
    .Y(_159_),
    .B1(_117_));
 sg13g2_a21oi_1 _251_ (.VSS(VSS),
    .VDD(VDD),
    .A1(\cnt_bin[4] ),
    .A2(net32),
    .Y(_049_),
    .B1(\cnt_bin[5] ));
 sg13g2_nand2b_1 _252_ (.Y(_160_),
    .B(_103_),
    .A_N(_058_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_nand2_1 _253_ (.Y(_161_),
    .A(_097_),
    .B(_105_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_nor2_1 _254_ (.A(_087_),
    .B(_100_),
    .Y(_162_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_nor2_1 _255_ (.A(_089_),
    .B(_101_),
    .Y(_163_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_or2_1 _256_ (.VSS(VSS),
    .VDD(VDD),
    .X(_164_),
    .B(_090_),
    .A(_079_));
 sg13g2_nand2b_1 _257_ (.Y(_165_),
    .B(_074_),
    .A_N(_069_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_or2_1 _258_ (.VSS(VSS),
    .VDD(VDD),
    .X(_166_),
    .B(_059_),
    .A(\tdc_m[31] ));
 sg13g2_a221oi_1 _259_ (.VDD(VDD),
    .VSS(VSS),
    .B2(_071_),
    .C1(_069_),
    .B1(_166_),
    .A1(_067_),
    .Y(_167_),
    .A2(_073_));
 sg13g2_o21ai_1 _260_ (.B1(_163_),
    .VDD(VDD),
    .Y(_168_),
    .VSS(VSS),
    .A1(_164_),
    .A2(_167_));
 sg13g2_a21oi_1 _261_ (.VSS(VSS),
    .VDD(VDD),
    .A1(_162_),
    .A2(_168_),
    .Y(_169_),
    .B1(_161_));
 sg13g2_nor2_1 _262_ (.A(net33),
    .B(_049_),
    .Y(_202_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_o21ai_1 _263_ (.B1(_159_),
    .VDD(VDD),
    .Y(_170_),
    .VSS(VSS),
    .A1(_160_),
    .A2(_169_));
 sg13g2_o21ai_1 _264_ (.B1(_124_),
    .VDD(VDD),
    .Y(_171_),
    .VSS(VSS),
    .A1(_113_),
    .A2(_119_));
 sg13g2_a21oi_1 _265_ (.VSS(VSS),
    .VDD(VDD),
    .A1(_158_),
    .A2(_170_),
    .Y(_172_),
    .B1(_171_));
 sg13g2_nor2_1 _266_ (.A(_138_),
    .B(_151_),
    .Y(_173_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_o21ai_1 _267_ (.B1(_173_),
    .VDD(VDD),
    .Y(_174_),
    .VSS(VSS),
    .A1(_157_),
    .A2(_172_));
 sg13g2_a21oi_1 _268_ (.VSS(VSS),
    .VDD(VDD),
    .A1(_156_),
    .A2(_174_),
    .Y(_175_),
    .B1(_155_));
 sg13g2_o21ai_1 _269_ (.B1(\tdc_m[0] ),
    .VDD(VDD),
    .Y(_176_),
    .VSS(VSS),
    .A1(_050_),
    .A2(_142_));
 sg13g2_nor2b_1 _270_ (.A(_175_),
    .B_N(_176_),
    .Y(net14),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_nand2_1 _271_ (.Y(_177_),
    .A(_156_),
    .B(_173_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_nor2_1 _272_ (.A(_157_),
    .B(_171_),
    .Y(_178_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_xor2_1 _273_ (.B(net32),
    .A(\cnt_bin[4] ),
    .X(_201_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_and2_1 _274_ (.A(_158_),
    .B(_159_),
    .X(_179_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_or2_1 _275_ (.VSS(VSS),
    .VDD(VDD),
    .X(_180_),
    .B(_161_),
    .A(_160_));
 sg13g2_nand2_1 _276_ (.Y(_181_),
    .A(_162_),
    .B(_163_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_nand3b_1 _277_ (.B(_063_),
    .C(_071_),
    .Y(_182_),
    .VDD(VDD),
    .VSS(VSS),
    .A_N(\tdc_m[31] ));
 sg13g2_nor2_1 _278_ (.A(_164_),
    .B(_165_),
    .Y(_183_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_a21oi_1 _279_ (.VSS(VSS),
    .VDD(VDD),
    .A1(_182_),
    .A2(_183_),
    .Y(_184_),
    .B1(_181_));
 sg13g2_o21ai_1 _280_ (.B1(_179_),
    .VDD(VDD),
    .Y(_185_),
    .VSS(VSS),
    .A1(_180_),
    .A2(_184_));
 sg13g2_a21oi_1 _281_ (.VSS(VSS),
    .VDD(VDD),
    .A1(_178_),
    .A2(_185_),
    .Y(_186_),
    .B1(_177_));
 sg13g2_nand2b_1 _282_ (.Y(_187_),
    .B(_176_),
    .A_N(_155_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_nor2_1 _283_ (.A(_186_),
    .B(_187_),
    .Y(net15),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_xor2_1 _284_ (.B(net34),
    .A(\cnt_bin[0] ),
    .X(_000_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_or2_1 _285_ (.VSS(VSS),
    .VDD(VDD),
    .X(_188_),
    .B(_187_),
    .A(_177_));
 sg13g2_nand2_1 _286_ (.Y(_189_),
    .A(_178_),
    .B(_179_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_nand2b_1 _287_ (.Y(_190_),
    .B(_183_),
    .A_N(_182_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_nor2_1 _288_ (.A(_180_),
    .B(_181_),
    .Y(_191_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_a21oi_1 _289_ (.VSS(VSS),
    .VDD(VDD),
    .A1(_190_),
    .A2(_191_),
    .Y(_192_),
    .B1(_189_));
 sg13g2_nor2_1 _290_ (.A(_188_),
    .B(_192_),
    .Y(net16),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_nor3_1 _291_ (.A(_180_),
    .B(_181_),
    .C(_190_),
    .Y(_193_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_nor3_1 _292_ (.A(_188_),
    .B(_189_),
    .C(_193_),
    .Y(net17),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_and2_1 _293_ (.A(net29),
    .B(\tdc_tap[0] ),
    .X(_010_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_and2_1 _294_ (.A(net29),
    .B(\tdc_tap[1] ),
    .X(_021_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_xnor2_1 _295_ (.Y(_200_),
    .A(\cnt_bin[3] ),
    .B(net31),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_and2_1 _296_ (.A(net30),
    .B(\tdc_tap[2] ),
    .X(_032_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_and2_1 _297_ (.A(net30),
    .B(\tdc_tap[3] ),
    .X(_035_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_and2_1 _298_ (.A(net30),
    .B(\tdc_tap[4] ),
    .X(_036_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_and2_1 _299_ (.A(net30),
    .B(\tdc_tap[5] ),
    .X(_037_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_and2_1 _300_ (.A(net29),
    .B(\tdc_tap[6] ),
    .X(_038_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_and2_1 _301_ (.A(net29),
    .B(\tdc_tap[7] ),
    .X(_039_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_and2_1 _302_ (.A(net29),
    .B(\tdc_tap[8] ),
    .X(_040_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_and2_1 _303_ (.A(net29),
    .B(\tdc_tap[9] ),
    .X(_041_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_and2_1 _304_ (.A(net28),
    .B(\tdc_tap[10] ),
    .X(_011_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_and2_1 _305_ (.A(net28),
    .B(\tdc_tap[11] ),
    .X(_012_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_xor2_1 _306_ (.B(_046_),
    .A(\cnt_bin[6] ),
    .X(_203_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_and2_1 _307_ (.A(net28),
    .B(\tdc_tap[12] ),
    .X(_013_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_and2_1 _308_ (.A(net28),
    .B(\tdc_tap[13] ),
    .X(_014_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_and2_1 _309_ (.A(net26),
    .B(\tdc_tap[14] ),
    .X(_015_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_and2_1 _310_ (.A(net26),
    .B(\tdc_tap[15] ),
    .X(_016_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_and2_1 _311_ (.A(net26),
    .B(\tdc_tap[16] ),
    .X(_017_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_and2_1 _312_ (.A(net26),
    .B(\tdc_tap[17] ),
    .X(_018_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_and2_1 _313_ (.A(net26),
    .B(\tdc_tap[18] ),
    .X(_019_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_and2_1 _314_ (.A(net26),
    .B(\tdc_tap[19] ),
    .X(_020_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_and2_1 _315_ (.A(net26),
    .B(\tdc_tap[20] ),
    .X(_022_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_and2_1 _316_ (.A(net26),
    .B(\tdc_tap[21] ),
    .X(_023_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_inv_1 _317_ (.VDD(VDD),
    .Y(_043_),
    .A(\tdc_q[28] ),
    .VSS(VSS));
 sg13g2_and2_1 _318_ (.A(net27),
    .B(\tdc_tap[28] ),
    .X(_030_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_and2_1 _319_ (.A(net27),
    .B(\tdc_tap[22] ),
    .X(_024_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_and2_1 _320_ (.A(net27),
    .B(\tdc_tap[23] ),
    .X(_025_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_and2_1 _321_ (.A(net27),
    .B(\tdc_tap[24] ),
    .X(_026_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_nor2b_1 _322_ (.A(\rosc_div[0] ),
    .B_N(net1),
    .Y(_007_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_o21ai_1 _323_ (.B1(net1),
    .VDD(VDD),
    .Y(_194_),
    .VSS(VSS),
    .A1(\rosc_div[1] ),
    .A2(\rosc_div[0] ));
 sg13g2_a21oi_1 _324_ (.VSS(VSS),
    .VDD(VDD),
    .A1(\rosc_div[1] ),
    .A2(\rosc_div[0] ),
    .Y(_008_),
    .B1(_194_));
 sg13g2_a21oi_1 _325_ (.VSS(VSS),
    .VDD(VDD),
    .A1(\rosc_div[1] ),
    .A2(\rosc_div[0] ),
    .Y(_195_),
    .B1(net12));
 sg13g2_nand3_1 _326_ (.B(\rosc_div[0] ),
    .C(net12),
    .A(\rosc_div[1] ),
    .Y(_196_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_nand2_1 _327_ (.Y(_197_),
    .A(net1),
    .B(_196_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_nor2_1 _328_ (.A(_195_),
    .B(_197_),
    .Y(_009_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_xor2_1 _329_ (.B(\cnt_bin[6] ),
    .A(\cnt_bin[7] ),
    .X(_006_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_and2_1 _330_ (.A(net27),
    .B(\tdc_tap[26] ),
    .X(_028_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_and2_1 _331_ (.A(net27),
    .B(\tdc_tap[29] ),
    .X(_031_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_and2_1 _332_ (.A(net29),
    .B(\tdc_tap[31] ),
    .X(_034_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_and2_1 _333_ (.A(net27),
    .B(\tdc_tap[27] ),
    .X(_029_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_and2_1 _334_ (.A(net29),
    .B(\tdc_tap[30] ),
    .X(_033_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_xor2_1 _335_ (.B(\cnt_bin[3] ),
    .A(\cnt_bin[4] ),
    .X(_003_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_xor2_1 _336_ (.B(\cnt_bin[2] ),
    .A(\cnt_bin[3] ),
    .X(_002_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_nor2_1 _337_ (.A(\tdc_q[2] ),
    .B(\tdc_q[1] ),
    .Y(_050_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_nand3_1 _338_ (.B(\cnt_bin[2] ),
    .C(\cnt_bin[0] ),
    .A(\cnt_bin[1] ),
    .Y(_044_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_or2_1 _339_ (.VSS(VSS),
    .VDD(VDD),
    .X(_051_),
    .B(\tdc_q[17] ),
    .A(\tdc_q[16] ));
 sg13g2_nand2_1 _340_ (.Y(_052_),
    .A(\tdc_q[15] ),
    .B(_051_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_a21o_1 _341_ (.A2(\tdc_q[14] ),
    .A1(\tdc_q[15] ),
    .B1(\tdc_q[16] ),
    .X(_053_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_nand2_1 _342_ (.Y(_054_),
    .A(\tdc_q[16] ),
    .B(\tdc_q[17] ),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_and3_1 _343_ (.X(_055_),
    .A(\tdc_q[14] ),
    .B(_052_),
    .C(_054_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_nand2_1 _344_ (.Y(_056_),
    .A(_053_),
    .B(_055_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_nand2b_1 _345_ (.Y(_057_),
    .B(_054_),
    .A_N(\tdc_q[18] ),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_nor2_1 _346_ (.A(_052_),
    .B(_057_),
    .Y(_058_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_and2_1 _347_ (.A(\tdc_q[29] ),
    .B(\tdc_q[30] ),
    .X(_059_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_nor2_1 _348_ (.A(\tdc_q[29] ),
    .B(\tdc_q[28] ),
    .Y(_060_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_nor2_2 _349_ (.A(_044_),
    .B(_042_),
    .Y(_045_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_or2_1 _350_ (.VSS(VSS),
    .VDD(VDD),
    .X(_061_),
    .B(\tdc_q[28] ),
    .A(\tdc_q[29] ));
 sg13g2_a21oi_1 _351_ (.VSS(VSS),
    .VDD(VDD),
    .A1(\tdc_q[29] ),
    .A2(\tdc_q[28] ),
    .Y(_062_),
    .B1(\tdc_q[30] ));
 sg13g2_or2_1 _352_ (.VSS(VSS),
    .VDD(VDD),
    .X(_063_),
    .B(_062_),
    .A(_060_));
 sg13g2_nor3_1 _353_ (.A(_059_),
    .B(_060_),
    .C(_062_),
    .Y(_064_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_a21o_1 _354_ (.A2(\tdc_q[28] ),
    .A1(\tdc_q[29] ),
    .B1(\tdc_q[27] ),
    .X(_065_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_nand2_1 _355_ (.Y(_066_),
    .A(\tdc_q[26] ),
    .B(\tdc_q[27] ),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_a21oi_1 _356_ (.VSS(VSS),
    .VDD(VDD),
    .A1(\tdc_q[26] ),
    .A2(\tdc_q[27] ),
    .Y(_067_),
    .B1(\tdc_q[28] ));
 sg13g2_nor2_1 _357_ (.A(\tdc_q[26] ),
    .B(\tdc_q[27] ),
    .Y(_068_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_a221oi_1 _358_ (.VDD(VDD),
    .VSS(VSS),
    .B2(_043_),
    .C1(_068_),
    .B1(_066_),
    .A1(_061_),
    .Y(_069_),
    .A2(_065_));
 sg13g2_nor3_1 _359_ (.A(\tdc_m[31] ),
    .B(_064_),
    .C(_069_),
    .Y(_070_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_and3_1 _360_ (.X(_046_),
    .A(\cnt_bin[5] ),
    .B(\cnt_bin[4] ),
    .C(_045_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_nand3_1 _361_ (.B(_062_),
    .C(_065_),
    .A(_061_),
    .Y(_071_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_o21ai_1 _362_ (.B1(\tdc_q[25] ),
    .VDD(VDD),
    .Y(_072_),
    .VSS(VSS),
    .A1(\tdc_q[26] ),
    .A2(\tdc_q[27] ));
 sg13g2_inv_1 _363_ (.VDD(VDD),
    .Y(_073_),
    .A(_072_),
    .VSS(VSS));
 sg13g2_nand3b_1 _364_ (.B(_066_),
    .C(_043_),
    .Y(_074_),
    .VDD(VDD),
    .VSS(VSS),
    .A_N(_072_));
 sg13g2_nand2_1 _365_ (.Y(_075_),
    .A(\tdc_q[24] ),
    .B(\tdc_q[25] ),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_a21o_1 _366_ (.A2(\tdc_q[25] ),
    .A1(\tdc_q[24] ),
    .B1(\tdc_q[26] ),
    .X(_076_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_or2_1 _367_ (.VSS(VSS),
    .VDD(VDD),
    .X(_077_),
    .B(\tdc_q[25] ),
    .A(\tdc_q[24] ));
 sg13g2_o21ai_1 _368_ (.B1(\tdc_q[23] ),
    .VDD(VDD),
    .Y(_078_),
    .VSS(VSS),
    .A1(\tdc_q[24] ),
    .A2(\tdc_q[25] ));
 sg13g2_nor2_1 _369_ (.A(_076_),
    .B(_078_),
    .Y(_079_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_or2_1 _370_ (.VSS(VSS),
    .VDD(VDD),
    .X(_080_),
    .B(_078_),
    .A(_076_));
 sg13g2_nand2_2 _371_ (.Y(_047_),
    .A(\cnt_bin[6] ),
    .B(_046_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_nand3_1 _372_ (.B(_074_),
    .C(_080_),
    .A(_071_),
    .Y(_081_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_or2_1 _373_ (.VSS(VSS),
    .VDD(VDD),
    .X(_082_),
    .B(\tdc_q[23] ),
    .A(\tdc_q[22] ));
 sg13g2_o21ai_1 _374_ (.B1(\tdc_q[21] ),
    .VDD(VDD),
    .Y(_083_),
    .VSS(VSS),
    .A1(\tdc_q[22] ),
    .A2(\tdc_q[23] ));
 sg13g2_a21o_1 _375_ (.A2(\tdc_q[21] ),
    .A1(\tdc_q[20] ),
    .B1(\tdc_q[22] ),
    .X(_084_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_nand2_1 _376_ (.Y(_085_),
    .A(\tdc_q[22] ),
    .B(\tdc_q[23] ),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_or2_1 _377_ (.VSS(VSS),
    .VDD(VDD),
    .X(_086_),
    .B(\tdc_q[21] ),
    .A(\tdc_q[20] ));
 sg13g2_and4_1 _378_ (.A(_083_),
    .B(_084_),
    .C(_085_),
    .D(_086_),
    .X(_087_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_a21o_1 _379_ (.A2(\tdc_q[23] ),
    .A1(\tdc_q[22] ),
    .B1(\tdc_q[24] ),
    .X(_088_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_and4_1 _380_ (.A(_075_),
    .B(_078_),
    .C(_082_),
    .D(_088_),
    .X(_089_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_and4_1 _381_ (.A(_066_),
    .B(_072_),
    .C(_076_),
    .D(_077_),
    .X(_090_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_xnor2_1 _382_ (.Y(_204_),
    .A(\cnt_bin[7] ),
    .B(_047_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_nor3_1 _383_ (.A(_087_),
    .B(_089_),
    .C(_090_),
    .Y(_091_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_o21ai_1 _384_ (.B1(_091_),
    .VDD(VDD),
    .Y(_092_),
    .VSS(VSS),
    .A1(_070_),
    .A2(_081_));
 sg13g2_nor2_1 _385_ (.A(\tdc_q[18] ),
    .B(\tdc_q[19] ),
    .Y(_093_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_o21ai_1 _386_ (.B1(\tdc_q[17] ),
    .VDD(VDD),
    .Y(_094_),
    .VSS(VSS),
    .A1(\tdc_q[18] ),
    .A2(\tdc_q[19] ));
 sg13g2_nand2_1 _387_ (.Y(_095_),
    .A(\tdc_q[18] ),
    .B(\tdc_q[19] ),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_a21oi_1 _388_ (.VSS(VSS),
    .VDD(VDD),
    .A1(\tdc_q[18] ),
    .A2(\tdc_q[19] ),
    .Y(_096_),
    .B1(\tdc_q[20] ));
 sg13g2_nand2b_1 _389_ (.Y(_097_),
    .B(_096_),
    .A_N(_094_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_inv_1 _390_ (.VDD(VDD),
    .Y(_098_),
    .A(_097_),
    .VSS(VSS));
 sg13g2_nand2_1 _391_ (.Y(_099_),
    .A(\tdc_q[19] ),
    .B(_086_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_nor2_1 _392_ (.A(_084_),
    .B(_099_),
    .Y(_100_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_xor2_1 _393_ (.B(\cnt_bin[6] ),
    .A(\cnt_bin[5] ),
    .X(_005_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_nor2_1 _394_ (.A(_083_),
    .B(_088_),
    .Y(_101_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_nor3_1 _395_ (.A(_098_),
    .B(_100_),
    .C(_101_),
    .Y(_102_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_nand4_1 _396_ (.B(_057_),
    .C(_094_),
    .A(_051_),
    .Y(_103_),
    .VDD(VDD),
    .VSS(VSS),
    .D(_095_));
 sg13g2_a21oi_1 _397_ (.VSS(VSS),
    .VDD(VDD),
    .A1(\tdc_q[20] ),
    .A2(\tdc_q[21] ),
    .Y(_104_),
    .B1(_093_));
 sg13g2_nand3b_1 _398_ (.B(_099_),
    .C(_104_),
    .Y(_105_),
    .VDD(VDD),
    .VSS(VSS),
    .A_N(_096_));
 sg13g2_nand2_1 _399_ (.Y(_106_),
    .A(_103_),
    .B(_105_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_a21oi_1 _400_ (.VSS(VSS),
    .VDD(VDD),
    .A1(_092_),
    .A2(_102_),
    .Y(_107_),
    .B1(_106_));
 sg13g2_o21ai_1 _401_ (.B1(_056_),
    .VDD(VDD),
    .Y(_108_),
    .VSS(VSS),
    .A1(_058_),
    .A2(_107_));
 sg13g2_nor2_1 _402_ (.A(\tdc_q[14] ),
    .B(\tdc_q[13] ),
    .Y(_109_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_a21oi_1 _403_ (.VSS(VSS),
    .VDD(VDD),
    .A1(\tdc_q[14] ),
    .A2(\tdc_q[13] ),
    .Y(_110_),
    .B1(\tdc_q[12] ));
 sg13g2_xor2_1 _404_ (.B(\cnt_bin[4] ),
    .A(\cnt_bin[5] ),
    .X(_004_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_nor2_1 _405_ (.A(_109_),
    .B(_110_),
    .Y(_111_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_nand2_1 _406_ (.Y(_112_),
    .A(\tdc_q[11] ),
    .B(\tdc_q[12] ),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_nand2b_1 _407_ (.Y(_113_),
    .B(_112_),
    .A_N(\tdc_q[13] ),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_o21ai_1 _408_ (.B1(_113_),
    .VDD(VDD),
    .Y(_114_),
    .VSS(VSS),
    .A1(\tdc_q[11] ),
    .A2(\tdc_q[12] ));
 sg13g2_nor2_1 _409_ (.A(_111_),
    .B(_114_),
    .Y(_115_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_a21oi_1 _410_ (.VSS(VSS),
    .VDD(VDD),
    .A1(\tdc_q[14] ),
    .A2(\tdc_q[13] ),
    .Y(_116_),
    .B1(\tdc_q[15] ));
 sg13g2_nor3_1 _411_ (.A(_053_),
    .B(_109_),
    .C(_116_),
    .Y(_117_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_nor2_1 _412_ (.A(_115_),
    .B(_117_),
    .Y(_118_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_o21ai_1 _413_ (.B1(\tdc_q[10] ),
    .VDD(VDD),
    .Y(_119_),
    .VSS(VSS),
    .A1(\tdc_q[11] ),
    .A2(\tdc_q[12] ));
 sg13g2_nor2_1 _414_ (.A(_113_),
    .B(_119_),
    .Y(_120_),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_dfrbpq_1 _415_ (.RESET_B(net25),
    .VSS(VSS),
    .VDD(VDD),
    .D(_007_),
    .Q(\rosc_div[0] ),
    .CLK(clknet_1_1__leaf_rosc_raw_i));
 sg13g2_dfrbpq_1 _416_ (.RESET_B(net25),
    .VSS(VSS),
    .VDD(VDD),
    .D(_008_),
    .Q(\rosc_div[1] ),
    .CLK(clknet_1_0__leaf_rosc_raw_i));
 sg13g2_dfrbpq_1 _417_ (.RESET_B(net25),
    .VSS(VSS),
    .VDD(VDD),
    .D(_009_),
    .Q(net12),
    .CLK(clknet_1_0__leaf_rosc_raw_i));
 sg13g2_dfrbpq_1 _418_ (.RESET_B(net25),
    .VSS(VSS),
    .VDD(VDD),
    .D(_010_),
    .Q(\tdc_m[0] ),
    .CLK(clknet_3_6__leaf_clk_ref_i));
 sg13g2_dfrbpq_1 _419_ (.RESET_B(net25),
    .VSS(VSS),
    .VDD(VDD),
    .D(_021_),
    .Q(\tdc_q[1] ),
    .CLK(clknet_3_7__leaf_clk_ref_i));
 sg13g2_dfrbpq_1 _420_ (.RESET_B(net25),
    .VSS(VSS),
    .VDD(VDD),
    .D(_032_),
    .Q(\tdc_q[2] ),
    .CLK(clknet_3_7__leaf_clk_ref_i));
 sg13g2_dfrbpq_1 _421_ (.RESET_B(net22),
    .VSS(VSS),
    .VDD(VDD),
    .D(_035_),
    .Q(\tdc_q[3] ),
    .CLK(clknet_3_7__leaf_clk_ref_i));
 sg13g2_dfrbpq_1 _422_ (.RESET_B(net23),
    .VSS(VSS),
    .VDD(VDD),
    .D(_036_),
    .Q(\tdc_q[4] ),
    .CLK(clknet_3_7__leaf_clk_ref_i));
 sg13g2_dfrbpq_1 _423_ (.RESET_B(net23),
    .VSS(VSS),
    .VDD(VDD),
    .D(_037_),
    .Q(\tdc_q[5] ),
    .CLK(clknet_3_6__leaf_clk_ref_i));
 sg13g2_dfrbpq_1 _424_ (.RESET_B(net24),
    .VSS(VSS),
    .VDD(VDD),
    .D(_038_),
    .Q(\tdc_q[6] ),
    .CLK(clknet_3_5__leaf_clk_ref_i));
 sg13g2_dfrbpq_1 _425_ (.RESET_B(net24),
    .VSS(VSS),
    .VDD(VDD),
    .D(_039_),
    .Q(\tdc_q[7] ),
    .CLK(clknet_3_5__leaf_clk_ref_i));
 sg13g2_dfrbpq_1 _426_ (.RESET_B(net24),
    .VSS(VSS),
    .VDD(VDD),
    .D(_040_),
    .Q(\tdc_q[8] ),
    .CLK(clknet_3_5__leaf_clk_ref_i));
 sg13g2_dfrbpq_1 _427_ (.RESET_B(net24),
    .VSS(VSS),
    .VDD(VDD),
    .D(_041_),
    .Q(\tdc_q[9] ),
    .CLK(clknet_3_5__leaf_clk_ref_i));
 sg13g2_dfrbpq_1 _428_ (.RESET_B(net19),
    .VSS(VSS),
    .VDD(VDD),
    .D(_011_),
    .Q(\tdc_q[10] ),
    .CLK(clknet_3_4__leaf_clk_ref_i));
 sg13g2_dfrbpq_1 _429_ (.RESET_B(net19),
    .VSS(VSS),
    .VDD(VDD),
    .D(_012_),
    .Q(\tdc_q[11] ),
    .CLK(clknet_3_4__leaf_clk_ref_i));
 sg13g2_dfrbpq_1 _430_ (.RESET_B(net19),
    .VSS(VSS),
    .VDD(VDD),
    .D(_013_),
    .Q(\tdc_q[12] ),
    .CLK(clknet_3_4__leaf_clk_ref_i));
 sg13g2_dfrbpq_1 _431_ (.RESET_B(net19),
    .VSS(VSS),
    .VDD(VDD),
    .D(_014_),
    .Q(\tdc_q[13] ),
    .CLK(clknet_3_4__leaf_clk_ref_i));
 sg13g2_dfrbpq_1 _432_ (.RESET_B(net18),
    .VSS(VSS),
    .VDD(VDD),
    .D(_015_),
    .Q(\tdc_q[14] ),
    .CLK(clknet_3_1__leaf_clk_ref_i));
 sg13g2_dfrbpq_1 _433_ (.RESET_B(net18),
    .VSS(VSS),
    .VDD(VDD),
    .D(_016_),
    .Q(\tdc_q[15] ),
    .CLK(clknet_3_1__leaf_clk_ref_i));
 sg13g2_dfrbpq_1 _434_ (.RESET_B(net18),
    .VSS(VSS),
    .VDD(VDD),
    .D(_017_),
    .Q(\tdc_q[16] ),
    .CLK(clknet_3_0__leaf_clk_ref_i));
 sg13g2_dfrbpq_1 _435_ (.RESET_B(net18),
    .VSS(VSS),
    .VDD(VDD),
    .D(_018_),
    .Q(\tdc_q[17] ),
    .CLK(clknet_3_1__leaf_clk_ref_i));
 sg13g2_dfrbpq_1 _436_ (.RESET_B(net18),
    .VSS(VSS),
    .VDD(VDD),
    .D(_019_),
    .Q(\tdc_q[18] ),
    .CLK(clknet_3_1__leaf_clk_ref_i));
 sg13g2_dfrbpq_1 _437_ (.RESET_B(net18),
    .VSS(VSS),
    .VDD(VDD),
    .D(_020_),
    .Q(\tdc_q[19] ),
    .CLK(clknet_3_0__leaf_clk_ref_i));
 sg13g2_dfrbpq_1 _438_ (.RESET_B(net18),
    .VSS(VSS),
    .VDD(VDD),
    .D(_022_),
    .Q(\tdc_q[20] ),
    .CLK(clknet_3_0__leaf_clk_ref_i));
 sg13g2_dfrbpq_1 _439_ (.RESET_B(net20),
    .VSS(VSS),
    .VDD(VDD),
    .D(_023_),
    .Q(\tdc_q[21] ),
    .CLK(clknet_3_0__leaf_clk_ref_i));
 sg13g2_dfrbpq_1 _440_ (.RESET_B(net20),
    .VSS(VSS),
    .VDD(VDD),
    .D(_024_),
    .Q(\tdc_q[22] ),
    .CLK(clknet_3_2__leaf_clk_ref_i));
 sg13g2_dfrbpq_1 _441_ (.RESET_B(net20),
    .VSS(VSS),
    .VDD(VDD),
    .D(_025_),
    .Q(\tdc_q[23] ),
    .CLK(clknet_3_2__leaf_clk_ref_i));
 sg13g2_dfrbpq_1 _442_ (.RESET_B(net20),
    .VSS(VSS),
    .VDD(VDD),
    .D(_026_),
    .Q(\tdc_q[24] ),
    .CLK(clknet_3_2__leaf_clk_ref_i));
 sg13g2_dfrbpq_1 _443_ (.RESET_B(net20),
    .VSS(VSS),
    .VDD(VDD),
    .D(_027_),
    .Q(\tdc_q[25] ),
    .CLK(clknet_3_2__leaf_clk_ref_i));
 sg13g2_dfrbpq_1 _444_ (.RESET_B(net20),
    .VSS(VSS),
    .VDD(VDD),
    .D(_028_),
    .Q(\tdc_q[26] ),
    .CLK(clknet_3_3__leaf_clk_ref_i));
 sg13g2_dfrbpq_1 _445_ (.RESET_B(net20),
    .VSS(VSS),
    .VDD(VDD),
    .D(_029_),
    .Q(\tdc_q[27] ),
    .CLK(clknet_3_3__leaf_clk_ref_i));
 sg13g2_dfrbpq_1 _446_ (.RESET_B(net20),
    .VSS(VSS),
    .VDD(VDD),
    .D(_030_),
    .Q(\tdc_q[28] ),
    .CLK(clknet_3_3__leaf_clk_ref_i));
 sg13g2_dfrbpq_1 _447_ (.RESET_B(net21),
    .VSS(VSS),
    .VDD(VDD),
    .D(_031_),
    .Q(\tdc_q[29] ),
    .CLK(clknet_3_3__leaf_clk_ref_i));
 sg13g2_dfrbpq_1 _448_ (.RESET_B(net25),
    .VSS(VSS),
    .VDD(VDD),
    .D(_033_),
    .Q(\tdc_q[30] ),
    .CLK(clknet_3_6__leaf_clk_ref_i));
 sg13g2_dfrbpq_1 _449_ (.RESET_B(net3),
    .VSS(VSS),
    .VDD(VDD),
    .D(_034_),
    .Q(\tdc_m[31] ),
    .CLK(clknet_3_6__leaf_clk_ref_i));
 sg13g2_dfrbpq_1 _450_ (.RESET_B(net22),
    .VSS(VSS),
    .VDD(VDD),
    .D(_001_),
    .Q(net5),
    .CLK(clknet_2_2__leaf_clk_div4_i_regs));
 sg13g2_dfrbpq_1 _451_ (.RESET_B(net22),
    .VSS(VSS),
    .VDD(VDD),
    .D(_002_),
    .Q(net6),
    .CLK(clknet_2_1__leaf_clk_div4_i_regs));
 sg13g2_dfrbpq_1 _452_ (.RESET_B(net22),
    .VSS(VSS),
    .VDD(VDD),
    .D(_003_),
    .Q(net7),
    .CLK(clknet_2_2__leaf_clk_div4_i_regs));
 sg13g2_dfrbpq_1 _453_ (.RESET_B(net22),
    .VSS(VSS),
    .VDD(VDD),
    .D(_004_),
    .Q(net8),
    .CLK(clknet_2_2__leaf_clk_div4_i_regs));
 sg13g2_dfrbpq_1 _454_ (.RESET_B(net22),
    .VSS(VSS),
    .VDD(VDD),
    .D(_005_),
    .Q(net9),
    .CLK(clknet_2_3__leaf_clk_div4_i_regs));
 sg13g2_dfrbpq_1 _455_ (.RESET_B(net23),
    .VSS(VSS),
    .VDD(VDD),
    .D(_006_),
    .Q(net10),
    .CLK(clknet_2_3__leaf_clk_div4_i_regs));
 sg13g2_dfrbpq_1 _456_ (.RESET_B(net23),
    .VSS(VSS),
    .VDD(VDD),
    .D(\cnt_bin[7] ),
    .Q(net11),
    .CLK(clknet_2_3__leaf_clk_div4_i_regs));
 sg13g2_dfrbpq_2 _457_ (.RESET_B(net18),
    .VSS(VSS),
    .VDD(VDD),
    .D(_198_),
    .Q(\cnt_bin[0] ),
    .CLK(clknet_2_0__leaf_clk_div4_i_regs));
 sg13g2_dfrbpq_2 _458_ (.RESET_B(net19),
    .VSS(VSS),
    .VDD(VDD),
    .D(_000_),
    .Q(\cnt_bin[1] ),
    .CLK(clknet_2_0__leaf_clk_div4_i_regs));
 sg13g2_dfrbpq_2 _459_ (.RESET_B(net19),
    .VSS(VSS),
    .VDD(VDD),
    .D(_199_),
    .Q(\cnt_bin[2] ),
    .CLK(clknet_2_0__leaf_clk_div4_i_regs));
 sg13g2_dfrbpq_1 _460_ (.RESET_B(net19),
    .VSS(VSS),
    .VDD(VDD),
    .D(_200_),
    .Q(\cnt_bin[3] ),
    .CLK(clknet_2_0__leaf_clk_div4_i_regs));
 sg13g2_dfrbpq_1 _461_ (.RESET_B(net24),
    .VSS(VSS),
    .VDD(VDD),
    .D(_201_),
    .Q(\cnt_bin[4] ),
    .CLK(clknet_2_1__leaf_clk_div4_i_regs));
 sg13g2_dfrbpq_1 _462_ (.RESET_B(net24),
    .VSS(VSS),
    .VDD(VDD),
    .D(_202_),
    .Q(\cnt_bin[5] ),
    .CLK(clknet_2_1__leaf_clk_div4_i_regs));
 sg13g2_dfrbpq_1 _463_ (.RESET_B(net22),
    .VSS(VSS),
    .VDD(VDD),
    .D(_203_),
    .Q(\cnt_bin[6] ),
    .CLK(clknet_2_1__leaf_clk_div4_i_regs));
 sg13g2_dfrbpq_1 _464_ (.RESET_B(net22),
    .VSS(VSS),
    .VDD(VDD),
    .D(_204_),
    .Q(\cnt_bin[7] ),
    .CLK(clknet_2_2__leaf_clk_div4_i_regs));
 sg13g2_buf_1 _465_ (.A(\cnt_bin[1] ),
    .X(net4),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_buf_16 clkbuf_0_clk_div4_i (.X(clknet_0_clk_div4_i),
    .A(delaynet_3_clk_div4),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_buf_16 clkbuf_0_clk_div4_i_regs (.X(clknet_0_clk_div4_i_regs),
    .A(clk_div4_i_regs),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_buf_16 clkbuf_0_clk_ref_i (.X(clknet_0_clk_ref_i),
    .A(clk_ref_i),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_buf_16 clkbuf_0_rosc_raw_i (.X(clknet_0_rosc_raw_i),
    .A(rosc_raw_i),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_buf_16 clkbuf_1_0__f_clk_div4_i (.X(clknet_1_0__leaf_clk_div4_i),
    .A(clknet_0_clk_div4_i),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_buf_16 clkbuf_1_0__f_rosc_raw_i (.X(clknet_1_0__leaf_rosc_raw_i),
    .A(clknet_0_rosc_raw_i),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_buf_16 clkbuf_1_1__f_rosc_raw_i (.X(clknet_1_1__leaf_rosc_raw_i),
    .A(clknet_0_rosc_raw_i),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_buf_16 clkbuf_2_0__f_clk_div4_i_regs (.X(clknet_2_0__leaf_clk_div4_i_regs),
    .A(clknet_0_clk_div4_i_regs),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_buf_16 clkbuf_2_1__f_clk_div4_i_regs (.X(clknet_2_1__leaf_clk_div4_i_regs),
    .A(clknet_0_clk_div4_i_regs),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_buf_16 clkbuf_2_2__f_clk_div4_i_regs (.X(clknet_2_2__leaf_clk_div4_i_regs),
    .A(clknet_0_clk_div4_i_regs),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_buf_16 clkbuf_2_3__f_clk_div4_i_regs (.X(clknet_2_3__leaf_clk_div4_i_regs),
    .A(clknet_0_clk_div4_i_regs),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_buf_16 clkbuf_3_0__f_clk_ref_i (.X(clknet_3_0__leaf_clk_ref_i),
    .A(clknet_0_clk_ref_i),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_buf_16 clkbuf_3_1__f_clk_ref_i (.X(clknet_3_1__leaf_clk_ref_i),
    .A(clknet_0_clk_ref_i),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_buf_16 clkbuf_3_2__f_clk_ref_i (.X(clknet_3_2__leaf_clk_ref_i),
    .A(clknet_0_clk_ref_i),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_buf_16 clkbuf_3_3__f_clk_ref_i (.X(clknet_3_3__leaf_clk_ref_i),
    .A(clknet_0_clk_ref_i),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_buf_16 clkbuf_3_4__f_clk_ref_i (.X(clknet_3_4__leaf_clk_ref_i),
    .A(clknet_0_clk_ref_i),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_buf_16 clkbuf_3_5__f_clk_ref_i (.X(clknet_3_5__leaf_clk_ref_i),
    .A(clknet_0_clk_ref_i),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_buf_16 clkbuf_3_6__f_clk_ref_i (.X(clknet_3_6__leaf_clk_ref_i),
    .A(clknet_0_clk_ref_i),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_buf_16 clkbuf_3_7__f_clk_ref_i (.X(clknet_3_7__leaf_clk_ref_i),
    .A(clknet_0_clk_ref_i),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_buf_16 clkbuf_regs_0_clk_div4 (.X(clk_div4_i_regs),
    .A(clk_div4_i),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_inv_1 clkload0 (.VDD(VDD),
    .A(clknet_2_3__leaf_clk_div4_i_regs),
    .VSS(VSS));
 sg13g2_inv_1 clkload1 (.VDD(VDD),
    .A(clknet_1_1__leaf_rosc_raw_i),
    .VSS(VSS));
 sg13g2_buf_8 delaybuf_0_clk_div4 (.A(clk_div4_i),
    .X(delaynet_0_clk_div4),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_buf_8 delaybuf_1_clk_div4 (.A(delaynet_0_clk_div4),
    .X(delaynet_1_clk_div4),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_buf_2 delaybuf_2_clk_div4 (.A(delaynet_1_clk_div4),
    .X(delaynet_2_clk_div4),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_buf_8 delaybuf_3_clk_div4 (.A(delaynet_2_clk_div4),
    .X(delaynet_3_clk_div4),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_buf_1 fanout18 (.A(net21),
    .X(net18),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_buf_1 fanout19 (.A(net21),
    .X(net19),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_buf_1 fanout20 (.A(net21),
    .X(net20),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_buf_1 fanout21 (.A(net3),
    .X(net21),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_buf_1 fanout22 (.A(net24),
    .X(net22),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_buf_1 fanout23 (.A(net24),
    .X(net23),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_buf_1 fanout24 (.A(net25),
    .X(net24),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_buf_1 fanout25 (.A(net3),
    .X(net25),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_buf_1 fanout26 (.A(net28),
    .X(net26),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_buf_1 fanout27 (.A(net28),
    .X(net27),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_buf_1 fanout28 (.A(net2),
    .X(net28),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_buf_1 fanout29 (.A(net2),
    .X(net29),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_buf_1 fanout30 (.A(net2),
    .X(net30),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_buf_1 \gen_tdc_dly[0].u_tdc_dly  (.A(\tdc_tap[0] ),
    .X(\tdc_tap[1] ),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_buf_1 \gen_tdc_dly[10].u_tdc_dly  (.A(\tdc_tap[10] ),
    .X(\tdc_tap[11] ),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_buf_1 \gen_tdc_dly[11].u_tdc_dly  (.A(\tdc_tap[11] ),
    .X(\tdc_tap[12] ),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_buf_1 \gen_tdc_dly[12].u_tdc_dly  (.A(\tdc_tap[12] ),
    .X(\tdc_tap[13] ),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_buf_1 \gen_tdc_dly[13].u_tdc_dly  (.A(\tdc_tap[13] ),
    .X(\tdc_tap[14] ),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_buf_1 \gen_tdc_dly[14].u_tdc_dly  (.A(\tdc_tap[14] ),
    .X(\tdc_tap[15] ),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_buf_1 \gen_tdc_dly[15].u_tdc_dly  (.A(\tdc_tap[15] ),
    .X(\tdc_tap[16] ),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_buf_1 \gen_tdc_dly[16].u_tdc_dly  (.A(\tdc_tap[16] ),
    .X(\tdc_tap[17] ),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_buf_1 \gen_tdc_dly[17].u_tdc_dly  (.A(\tdc_tap[17] ),
    .X(\tdc_tap[18] ),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_buf_1 \gen_tdc_dly[18].u_tdc_dly  (.A(\tdc_tap[18] ),
    .X(\tdc_tap[19] ),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_buf_1 \gen_tdc_dly[19].u_tdc_dly  (.A(\tdc_tap[19] ),
    .X(\tdc_tap[20] ),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_buf_1 \gen_tdc_dly[1].u_tdc_dly  (.A(\tdc_tap[1] ),
    .X(\tdc_tap[2] ),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_buf_1 \gen_tdc_dly[20].u_tdc_dly  (.A(\tdc_tap[20] ),
    .X(\tdc_tap[21] ),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_buf_1 \gen_tdc_dly[21].u_tdc_dly  (.A(\tdc_tap[21] ),
    .X(\tdc_tap[22] ),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_buf_1 \gen_tdc_dly[22].u_tdc_dly  (.A(\tdc_tap[22] ),
    .X(\tdc_tap[23] ),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_buf_1 \gen_tdc_dly[23].u_tdc_dly  (.A(\tdc_tap[23] ),
    .X(\tdc_tap[24] ),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_buf_1 \gen_tdc_dly[24].u_tdc_dly  (.A(\tdc_tap[24] ),
    .X(\tdc_tap[25] ),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_buf_1 \gen_tdc_dly[25].u_tdc_dly  (.A(\tdc_tap[25] ),
    .X(\tdc_tap[26] ),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_buf_1 \gen_tdc_dly[26].u_tdc_dly  (.A(\tdc_tap[26] ),
    .X(\tdc_tap[27] ),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_buf_1 \gen_tdc_dly[27].u_tdc_dly  (.A(\tdc_tap[27] ),
    .X(\tdc_tap[28] ),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_buf_1 \gen_tdc_dly[28].u_tdc_dly  (.A(\tdc_tap[28] ),
    .X(\tdc_tap[29] ),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_buf_1 \gen_tdc_dly[29].u_tdc_dly  (.A(\tdc_tap[29] ),
    .X(\tdc_tap[30] ),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_buf_1 \gen_tdc_dly[2].u_tdc_dly  (.A(\tdc_tap[2] ),
    .X(\tdc_tap[3] ),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_buf_1 \gen_tdc_dly[30].u_tdc_dly  (.A(\tdc_tap[30] ),
    .X(\tdc_tap[31] ),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_buf_1 \gen_tdc_dly[3].u_tdc_dly  (.A(\tdc_tap[3] ),
    .X(\tdc_tap[4] ),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_buf_1 \gen_tdc_dly[4].u_tdc_dly  (.A(\tdc_tap[4] ),
    .X(\tdc_tap[5] ),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_buf_1 \gen_tdc_dly[5].u_tdc_dly  (.A(\tdc_tap[5] ),
    .X(\tdc_tap[6] ),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_buf_1 \gen_tdc_dly[6].u_tdc_dly  (.A(\tdc_tap[6] ),
    .X(\tdc_tap[7] ),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_buf_1 \gen_tdc_dly[7].u_tdc_dly  (.A(\tdc_tap[7] ),
    .X(\tdc_tap[8] ),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_buf_1 \gen_tdc_dly[8].u_tdc_dly  (.A(\tdc_tap[8] ),
    .X(\tdc_tap[9] ),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_buf_1 \gen_tdc_dly[9].u_tdc_dly  (.A(\tdc_tap[9] ),
    .X(\tdc_tap[10] ),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_buf_1 input1 (.A(ams_rosc_en_i),
    .X(net1),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_buf_1 input2 (.A(ams_tdc_en_i),
    .X(net2),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_buf_1 input3 (.A(rst_n_i),
    .X(net3),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_buf_1 output10 (.A(net10),
    .X(dco_cnt_gray_o[6]),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_buf_1 output11 (.A(net11),
    .X(dco_cnt_gray_o[7]),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_buf_1 output12 (.A(net12),
    .X(rosc_clk_o),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_buf_1 output13 (.A(net13),
    .X(tdc_code_o[0]),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_buf_1 output14 (.A(net14),
    .X(tdc_code_o[1]),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_buf_1 output15 (.A(net15),
    .X(tdc_code_o[2]),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_buf_1 output16 (.A(net16),
    .X(tdc_code_o[3]),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_buf_1 output17 (.A(net17),
    .X(tdc_code_o[4]),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_buf_1 output4 (.A(net4),
    .X(dco_cnt_gray_o[0]),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_buf_1 output5 (.A(net5),
    .X(dco_cnt_gray_o[1]),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_buf_1 output6 (.A(net6),
    .X(dco_cnt_gray_o[2]),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_buf_1 output7 (.A(net7),
    .X(dco_cnt_gray_o[3]),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_buf_1 output8 (.A(net8),
    .X(dco_cnt_gray_o[4]),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_buf_1 output9 (.A(net9),
    .X(dco_cnt_gray_o[5]),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_buf_1 rebuffer31 (.A(_044_),
    .X(net31),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_buf_1 rebuffer32 (.A(_045_),
    .X(net32),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_buf_1 rebuffer33 (.A(_046_),
    .X(net33),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_buf_1 rebuffer34 (.A(\cnt_bin[1] ),
    .X(net34),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_buf_1 rebuffer35 (.A(\cnt_bin[1] ),
    .X(net35),
    .VDD(VDD),
    .VSS(VSS));
 sg13g2_and2_1 u_tdc_gate (.A(clknet_1_0__leaf_clk_div4_i),
    .B(net30),
    .X(\tdc_tap[0] ),
    .VDD(VDD),
    .VSS(VSS));
endmodule
