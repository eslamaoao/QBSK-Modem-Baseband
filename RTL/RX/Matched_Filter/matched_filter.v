module matched_filter 
(
input wire CLK,RST,
input wire matched_filter_en,
input wire  signed  [3:0] matched_filter_in,    

output reg  signed [8:0] matched_filter_out,  
output reg matched_filter_valid
);

reg signed [3:0] tap    [159:0]; 
//reg signed [15:0] buffer [158:0];
reg signed [8:0] delay  [158:0];
integer i;

always@(posedge CLK or negedge RST)
 begin
	if(!RST)
	 begin	
		tap[0] <= 3'd 0 ;
		tap[1] <= 3'd 0 ;
		tap[2] <= 3'd 0 ;
		tap[3] <= 3'd 0 ;
		tap[4] <= 3'd 0 ;
		tap[5] <= 3'd 0 ;
		tap[6] <= 3'd 0 ;
		tap[7] <= 3'd 0 ;
		tap[8] <= 3'd 0 ;
		tap[9] <= 3'd 0 ;
		tap[10] <= 3'd 0 ;
		tap[11] <= 3'd 0 ;
		tap[12] <= 3'd 0 ;
		tap[13] <= 3'd 0 ;
		tap[14] <= 3'd 0 ;
		tap[15] <= 3'd 0 ;
		tap[16] <= 3'd 0 ;
		tap[17] <= 3'd 0 ;
		tap[18] <= 3'd 0 ;
		tap[19] <= 3'd 0 ;
		tap[20] <= 3'd 0 ;
		tap[21] <= 3'd 0 ;
		tap[22] <= 3'd 0 ;
		tap[23] <= 3'd 0 ;
		tap[24] <= 3'd 0 ;
		tap[25] <= 3'd 0 ;
		tap[26] <= 3'd 0 ;
		tap[27] <= 3'd 0 ;
		tap[28] <= 3'd 0 ;
		tap[29] <= 3'd 0 ;
		tap[30] <= 3'd 0 ;
		tap[31] <= 3'd 0 ;
		tap[32] <= 3'd 0 ;
		tap[33] <= 3'd 0 ;
		tap[34] <= 3'd 0 ;
		tap[35] <= 3'd 0 ;
		tap[36] <= 3'd 0 ;
		tap[37] <= 3'd 0 ;
		tap[38] <= 3'd 0 ;
		tap[39] <= 3'd 0 ;
		tap[40] <= 3'd 0 ;
		tap[41] <= 3'd 0 ;
		tap[42] <= 3'd 0 ;
		tap[43] <= 3'd 0 ;
		tap[44] <= 3'd 0 ;
		tap[45] <= 3'd 0 ;
		tap[46] <= 3'd 0 ;
		tap[47] <= 3'd 0 ;
		tap[48] <= 3'd 0 ;
		tap[49] <= 3'd 0 ;
		tap[50] <= 3'd 0 ;
		tap[51] <= 3'd 0 ;
		tap[52] <= 3'd 0 ;
		tap[53] <= 3'd 0 ;
		tap[54] <= 3'd 0 ;
		tap[55] <= 3'd 0 ;
		tap[56] <= 3'd 0 ;
		tap[57] <= 3'd 0 ;
		tap[58] <= 3'd 0 ;
		tap[59] <= 3'd 0 ;
		tap[60] <= 3'd 0 ;
		tap[61] <= 3'd 0 ;
		tap[62] <= 3'd 0 ;
		tap[63] <= 3'd 0 ;
		tap[64] <= 3'd 0 ;
		tap[65] <= 3'd 0 ;
		tap[66] <= 3'd 0 ;
		tap[67] <= 3'd 0 ;
		tap[68] <= 3'd 0 ;
		tap[69] <= 3'd 0 ;
		tap[70] <= 3'd 0 ;
		tap[71] <= 3'd 0 ;
		tap[72] <= 3'd 0 ;
		tap[73] <= 3'd 0 ;
		tap[74] <= 3'd 0 ;
		tap[75] <= 3'd 1 ;
		tap[76] <= 3'd 2 ;
		tap[77] <= 3'd 3 ;
		tap[78] <= 3'd 5 ;
		tap[79] <= 3'd 5 ;
		tap[80] <= 3'd 6 ;
		tap[81] <= 3'd 5 ;
		tap[82] <= 3'd 5 ;
		tap[83] <= 3'd 3 ;
		tap[84] <= 3'd 2 ;
		tap[85] <= 3'd 1 ;
		tap[86] <= 3'd 0 ;
		tap[87] <= 3'd 0 ;
		tap[88] <= 3'd 0 ;
		tap[89] <= 3'd 0 ;
		tap[90] <= 3'd 0 ;
		tap[91] <= 3'd 0 ;
		tap[92] <= 3'd 0 ;
		tap[93] <= 3'd 0 ;
		tap[94] <= 3'd 0 ;
		tap[95] <= 3'd 0 ;
		tap[96] <= 3'd 0 ;
		tap[97] <= 3'd 0 ;
		tap[98] <= 3'd 0 ;
		tap[99] <= 3'd 0 ;
		tap[100] <= 3'd 0 ;
		tap[101] <= 3'd 0 ;
		tap[102] <= 3'd 0 ;
		tap[103] <= 3'd 0 ;
		tap[104] <= 3'd 0 ;
		tap[105] <= 3'd 0 ;
		tap[106] <= 3'd 0 ;
		tap[107] <= 3'd 0 ;
		tap[108] <= 3'd 0 ;
		tap[109] <= 3'd 0 ;
		tap[110] <= 3'd 0 ;
		tap[111] <= 3'd 0 ;
		tap[112] <= 3'd 0 ;
		tap[113] <= 3'd 0 ;
		tap[114] <= 3'd 0 ;
		tap[115] <= 3'd 0 ;
		tap[116] <= 3'd 0 ;
		tap[117] <= 3'd 0 ;
		tap[118] <= 3'd 0 ;
		tap[119] <= 3'd 0 ;
		tap[120] <= 3'd 0 ;
		tap[121] <= 3'd 0 ;
		tap[122] <= 3'd 0 ;
		tap[123] <= 3'd 0 ;
		tap[124] <= 3'd 0 ;
		tap[125] <= 3'd 0 ;
		tap[126] <= 3'd 0 ;
		tap[127] <= 3'd 0 ;
		tap[128] <= 3'd 0 ;
		tap[129] <= 3'd 0 ;
		tap[130] <= 3'd 0 ;
		tap[131] <= 3'd 0 ;
		tap[132] <= 3'd 0 ;
		tap[133] <= 3'd 0 ;
		tap[134] <= 3'd 0 ;
		tap[135] <= 3'd 0 ;
		tap[136] <= 3'd 0 ;
		tap[137] <= 3'd 0 ;
		tap[138] <= 3'd 0 ;
		tap[139] <= 3'd 0 ;
		tap[140] <= 3'd 0 ;
		tap[141] <= 3'd 0 ;
		tap[142] <= 3'd 0 ;
		tap[143] <= 3'd 0 ;
		tap[144] <= 3'd 0 ;
		tap[145] <= 3'd 0 ;
		tap[146] <= 3'd 0 ;
		tap[147] <= 3'd 0 ;
		tap[148] <= 3'd 0 ;
		tap[149] <= 3'd 0 ;
		tap[150] <= 3'd 0 ;
		tap[151] <= 3'd 0 ;
		tap[152] <= 3'd 0 ;
		tap[153] <= 3'd 0 ;
		tap[154] <= 3'd 0 ;
		tap[155] <= 3'd 0 ;
		tap[156] <= 3'd 0 ;
		tap[157] <= 3'd 0 ;
		tap[158] <= 3'd 0 ;
		tap[159] <= 3'd 0 ;
	 end
	else
	 begin
		tap[0] <= 3'd 0 ;
		tap[1] <= 3'd 0 ;
		tap[2] <= 3'd 0 ;
		tap[3] <= 3'd 0 ;
		tap[4] <= 3'd 0 ;
		tap[5] <= 3'd 0 ;
		tap[6] <= 3'd 0 ;
		tap[7] <= 3'd 0 ;
		tap[8] <= 3'd 0 ;
		tap[9] <= 3'd 0 ;
		tap[10] <= 3'd 0 ;
		tap[11] <= 3'd 0 ;
		tap[12] <= 3'd 0 ;
		tap[13] <= 3'd 0 ;
		tap[14] <= 3'd 0 ;
		tap[15] <= 3'd 0 ;
		tap[16] <= 3'd 0 ;
		tap[17] <= 3'd 0 ;
		tap[18] <= 3'd 0 ;
		tap[19] <= 3'd 0 ;
		tap[20] <= 3'd 0 ;
		tap[21] <= 3'd 0 ;
		tap[22] <= 3'd 0 ;
		tap[23] <= 3'd 0 ;
		tap[24] <= 3'd 0 ;
		tap[25] <= 3'd 0 ;
		tap[26] <= 3'd 0 ;
		tap[27] <= 3'd 0 ;
		tap[28] <= 3'd 0 ;
		tap[29] <= 3'd 0 ;
		tap[30] <= 3'd 0 ;
		tap[31] <= 3'd 0 ;
		tap[32] <= 3'd 0 ;
		tap[33] <= 3'd 0 ;
		tap[34] <= 3'd 0 ;
		tap[35] <= 3'd 0 ;
		tap[36] <= 3'd 0 ;
		tap[37] <= 3'd 0 ;
		tap[38] <= 3'd 0 ;
		tap[39] <= 3'd 0 ;
		tap[40] <= 3'd 0 ;
		tap[41] <= 3'd 0 ;
		tap[42] <= 3'd 0 ;
		tap[43] <= 3'd 0 ;
		tap[44] <= 3'd 0 ;
		tap[45] <= 3'd 0 ;
		tap[46] <= 3'd 0 ;
		tap[47] <= 3'd 0 ;
		tap[48] <= 3'd 0 ;
		tap[49] <= 3'd 0 ;
		tap[50] <= 3'd 0 ;
		tap[51] <= 3'd 0 ;
		tap[52] <= 3'd 0 ;
		tap[53] <= 3'd 0 ;
		tap[54] <= 3'd 0 ;
		tap[55] <= 3'd 0 ;
		tap[56] <= 3'd 0 ;
		tap[57] <= 3'd 0 ;
		tap[58] <= 3'd 0 ;
		tap[59] <= 3'd 0 ;
		tap[60] <= 3'd 0 ;
		tap[61] <= 3'd 0 ;
		tap[62] <= 3'd 0 ;
		tap[63] <= 3'd 0 ;
		tap[64] <= 3'd 0 ;
		tap[65] <= 3'd 0 ;
		tap[66] <= 3'd 0 ;
		tap[67] <= 3'd 0 ;
		tap[68] <= 3'd 0 ;
		tap[69] <= 3'd 0 ;
		tap[70] <= 3'd 0 ;
		tap[71] <= 3'd 0 ;
		tap[72] <= 3'd 0 ;
		tap[73] <= 3'd 0 ;
		tap[74] <= 3'd 0 ;
		tap[75] <= 3'd 1 ;
		tap[76] <= 3'd 2 ;
		tap[77] <= 3'd 3 ;
		tap[78] <= 3'd 5 ;
		tap[79] <= 3'd 5 ;
		tap[80] <= 3'd 6 ;
		tap[81] <= 3'd 5 ;
		tap[82] <= 3'd 5 ;
		tap[83] <= 3'd 3 ;
		tap[84] <= 3'd 2 ;
		tap[85] <= 3'd 1 ;
		tap[86] <= 3'd 0 ;
		tap[87] <= 3'd 0 ;
		tap[88] <= 3'd 0 ;
		tap[89] <= 3'd 0 ;
		tap[90] <= 3'd 0 ;
		tap[91] <= 3'd 0 ;
		tap[92] <= 3'd 0 ;
		tap[93] <= 3'd 0 ;
		tap[94] <= 3'd 0 ;
		tap[95] <= 3'd 0 ;
		tap[96] <= 3'd 0 ;
		tap[97] <= 3'd 0 ;
		tap[98] <= 3'd 0 ;
		tap[99] <= 3'd 0 ;
		tap[100] <= 3'd 0 ;
		tap[101] <= 3'd 0 ;
		tap[102] <= 3'd 0 ;
		tap[103] <= 3'd 0 ;
		tap[104] <= 3'd 0 ;
		tap[105] <= 3'd 0 ;
		tap[106] <= 3'd 0 ;
		tap[107] <= 3'd 0 ;
		tap[108] <= 3'd 0 ;
		tap[109] <= 3'd 0 ;
		tap[110] <= 3'd 0 ;
		tap[111] <= 3'd 0 ;
		tap[112] <= 3'd 0 ;
		tap[113] <= 3'd 0 ;
		tap[114] <= 3'd 0 ;
		tap[115] <= 3'd 0 ;
		tap[116] <= 3'd 0 ;
		tap[117] <= 3'd 0 ;
		tap[118] <= 3'd 0 ;
		tap[119] <= 3'd 0 ;
		tap[120] <= 3'd 0 ;
		tap[121] <= 3'd 0 ;
		tap[122] <= 3'd 0 ;
		tap[123] <= 3'd 0 ;
		tap[124] <= 3'd 0 ;
		tap[125] <= 3'd 0 ;
		tap[126] <= 3'd 0 ;
		tap[127] <= 3'd 0 ;
		tap[128] <= 3'd 0 ;
		tap[129] <= 3'd 0 ;
		tap[130] <= 3'd 0 ;
		tap[131] <= 3'd 0 ;
		tap[132] <= 3'd 0 ;
		tap[133] <= 3'd 0 ;
		tap[134] <= 3'd 0 ;
		tap[135] <= 3'd 0 ;
		tap[136] <= 3'd 0 ;
		tap[137] <= 3'd 0 ;
		tap[138] <= 3'd 0 ;
		tap[139] <= 3'd 0 ;
		tap[140] <= 3'd 0 ;
		tap[141] <= 3'd 0 ;
		tap[142] <= 3'd 0 ;
		tap[143] <= 3'd 0 ;
		tap[144] <= 3'd 0 ;
		tap[145] <= 3'd 0 ;
		tap[146] <= 3'd 0 ;
		tap[147] <= 3'd 0 ;
		tap[148] <= 3'd 0 ;
		tap[149] <= 3'd 0 ;
		tap[150] <= 3'd 0 ;
		tap[151] <= 3'd 0 ;
		tap[152] <= 3'd 0 ;
		tap[153] <= 3'd 0 ;
		tap[154] <= 3'd 0 ;
		tap[155] <= 3'd 0 ;
		tap[156] <= 3'd 0 ;
		tap[157] <= 3'd 0 ;
		tap[158] <= 3'd 0 ;
		tap[159] <= 3'd 0 ;
	 end
 end

//////////DELAYS//////////////////
always@(posedge CLK or negedge RST)
 begin
	if(!RST)
	 begin
		for(i=0;i<159;i=i+1)
		 delay[i] <= 9'd0;
	 end
	else
	 begin
		for(i=0;i<158;i=i+1)
		 delay[i]<= delay[i+1]+(matched_filter_in * tap[i+1]);
		 
		//delay[i]<= delay[i+1]+buffer[i+1];
					
		delay[158] <= tap[159] * matched_filter_in;
	 end
		
		
	 
 end


/*
//////////// BUFFERSSS ///////////////
always@(posedge CLK or negedge RST)
 begin
	if(!RST)
	 begin
		for(i=0;i<159;i=i+1)
		 buffer[i] <= 0;
	 end
	 
	else
	 begin
		for(i=0;i<159;i=i+1)
		 buffer[i] <= tap[i] * matched_filter_in;
	 end
 end
 */
 
 ////output//////
 
 //assign matched_filter_out = delay[0] + buffer[0];
 
 always@(posedge CLK or negedge RST)
  begin
	if(!RST)
	 begin
	 matched_filter_out   <= 9'd0 ;
	 matched_filter_valid <= 1'b0 ;
	 end
	else
	 begin
		if(!matched_filter_en)
		 begin
			matched_filter_out   <= 9'd0 ;
			matched_filter_valid <= 1'b0 ;
		 end
		else
		 begin
			matched_filter_out <= delay[0] + (tap[0]*matched_filter_in);
			matched_filter_valid <= 1'b1 ;
		 end
	 end
  end
 
endmodule 

