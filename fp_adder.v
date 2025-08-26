`default_nettype none

module fp_adder (
    input wire [31:0] a,
    input wire [31:0] b,
    output wire [31:0] s
);

wire sign_a = a [31];
wire [7:0] exponent_a = a[30:23];
wire [22:0] fraction_a = a[22:0];

wire sign_b = b [31];
wire [7:0] exponent_b = b[30:23];
wire [22:0] fraction_b = b[22:0];

wire implicit_digit_a = (exponent_a == 8'h00) ? 1'b0 : 1'b1;
wire implicit_digit_b = (exponent_b == 8'h00) ? 1'b0 : 1'b1;

wire [28:0] extended_fraction_a = {2'b00, implicit_digit_a, fraction_a, 3'b000};
wire [28:0] extended_fraction_b = {2'b00, implicit_digit_b, fraction_b, 3'b000};

wire [7:0] revised_exponent_a = (exponent_a == 8'h00) ? 8'h01 : exponent_a;
wire [7:0] revised_exponent_b = (exponent_b == 8'h00) ? 8'h01 : exponent_b;

wire exponent_a_gt_b = (revised_exponent_a > revised_exponent_b) ? 1'b1 : 1'b0;
wire exponent_a_st_b = (revised_exponent_a < revised_exponent_b) ? 1'b1 : 1'b0;
wire exponent_a_euqals_b = (revised_exponent_a == revised_exponent_b) ? 1'b1 : 1'b0;

wire fraction_a_gt_b = (extended_fraction_a > extended_fraction_b);
wire fraction_a_st_b = (extended_fraction_a < extended_fraction_b);
wire fraction_a_equals_b = (extended_fraction_a == extended_fraction_b);

wire [7:0] larger_number_exponent = (exponent_a_gt_b) ? revised_exponent_a : ((exponent_a_st_b) ? revised_exponent_b : ((fraction_a_gt_b) ? revised_exponent_a : revised_exponent_b));
wire [7:0] smaller_number_exponent = (exponent_a_gt_b) ? revised_exponent_b : ((exponent_a_st_b) ? revised_exponent_a : ((fraction_a_gt_b) ? revised_exponent_b : revised_exponent_a));

wire [28:0] larger_number_fraction = (exponent_a_gt_b) ? extended_fraction_a : ((exponent_a_st_b) ? extended_fraction_b : ((fraction_a_gt_b) ? extended_fraction_a : extended_fraction_b));
wire [28:0] smaller_number_fraction = (exponent_a_gt_b) ? extended_fraction_b : ((exponent_a_st_b) ? extended_fraction_a : ((fraction_a_gt_b) ? extended_fraction_b : extended_fraction_a));

wire larger_number_sign = (exponent_a_gt_b) ? sign_a : ((exponent_a_st_b) ? sign_b : ((fraction_a_gt_b) ? sign_a : sign_b));
wire smaller_number_sign = (exponent_a_gt_b) ? sign_b : ((exponent_a_st_b) ? sign_a : ((fraction_a_gt_b) ? sign_b : sign_a));

wire [7:0] exponent_difference = larger_number_exponent - smaller_number_exponent;

wire [28:0] smaller_fraction_shifted;

wire [28:0] mask = ~((~29'b0) <<< (exponent_difference + 1)); 
wire smaller_number_sticky = |(smaller_number_fraction & mask);

assign smaller_fraction_shifted = smaller_number_fraction >> exponent_difference;

wire [28:0] smaller_fraction_with_sticky = {smaller_fraction_shifted[28:1], smaller_number_sticky};

wire [28:0] smaller_number_fraction_2com = (smaller_number_sign) ? (~smaller_fraction_with_sticky + 1) : smaller_fraction_with_sticky;
wire [28:0] larger_number_fraction_2com = (larger_number_sign) ? (~larger_number_fraction + 1) : larger_number_fraction;

wire [28:0] addition_result_fraction_2com = smaller_number_fraction_2com + larger_number_fraction_2com;

wire addition_result_sign = addition_result_fraction_2com[28];
wire [7:0] addition_result_exponent = larger_number_exponent;
wire [28:0] addition_result_fraction = (addition_result_sign) ? (~addition_result_fraction_2com + 1) : addition_result_fraction_2com;

wire [29:0] addition_result_shifted_fraction = {addition_result_fraction >> 1, addition_result_fraction[0]};
wire [7:0] addition_result_shifted_exponent = addition_result_exponent + 1;

wire [7:0] leading_one_position;

assign leading_one_position = addition_result_shifted_fraction[29] ? 29 :
                              addition_result_shifted_fraction[28] ? 28 :
                              addition_result_shifted_fraction[27] ? 27 :
                              addition_result_shifted_fraction[26] ? 26 :
                              addition_result_shifted_fraction[25] ? 25 :
                              addition_result_shifted_fraction[24] ? 24 :
                              addition_result_shifted_fraction[23] ? 23 :
                              addition_result_shifted_fraction[22] ? 22 :
                              addition_result_shifted_fraction[21] ? 21 :
                              addition_result_shifted_fraction[20] ? 20 :
                              addition_result_shifted_fraction[19] ? 19 :
                              addition_result_shifted_fraction[18] ? 18 :
                              addition_result_shifted_fraction[17] ? 17 :
                              addition_result_shifted_fraction[16] ? 16 :
                              addition_result_shifted_fraction[15] ? 15 :
                              addition_result_shifted_fraction[14] ? 14 :
                              addition_result_shifted_fraction[13] ? 13 :
                              addition_result_shifted_fraction[12] ? 12 :
                              addition_result_shifted_fraction[11] ? 11 :
                              addition_result_shifted_fraction[10] ? 10 :
                              addition_result_shifted_fraction[9] ? 9 :
                              addition_result_shifted_fraction[8] ? 8 :
                              addition_result_shifted_fraction[7] ? 7 :
                              addition_result_shifted_fraction[6] ? 6 :
                              addition_result_shifted_fraction[5] ? 5 :
                              addition_result_shifted_fraction[4] ? 4 :
                              addition_result_shifted_fraction[3] ? 3 :
                              addition_result_shifted_fraction[2] ? 2 :
                              addition_result_shifted_fraction[1] ? 1 :
                              addition_result_shifted_fraction[0] ? 0 : 0;

wire [7:0] final_result_exponent;
wire final_result_sign;
wire [29:0] final_result_fraction_extended;

wire [7:0] right_shift_value = 'd27 - leading_one_position;

wire [7:0] final_shift_value = ((right_shift_value <= addition_result_shifted_exponent) || leading_one_position == 8'h00) ? right_shift_value : (addition_result_shifted_exponent);

assign final_result_fraction_extended = (final_result_exponent == 8'h00) ? addition_result_shifted_fraction << (final_shift_value + 1) : (addition_result_shifted_fraction << (final_shift_value + 2));
assign final_result_exponent = (addition_result_fraction == 0) ? 0 :(right_shift_value >= addition_result_shifted_exponent) ? 8'h00 : addition_result_shifted_exponent - final_shift_value;
assign final_result_sign = (addition_result_fraction == 0) ? 0 : addition_result_sign;

wire seventh_bit = final_result_fraction_extended[0];
wire sixth_bit = final_result_fraction_extended[1];
wire fifth_bit = final_result_fraction_extended[2];
wire forth_bit = final_result_fraction_extended[3];
wire third_bit = final_result_fraction_extended[4];
wire second_bit = final_result_fraction_extended[5];
wire first_bit = final_result_fraction_extended[6];

wire round_up = (first_bit & second_bit) | (~first_bit & second_bit & (third_bit | forth_bit | fifth_bit | sixth_bit | seventh_bit));

wire [30:0] final_result_fraction_rounded = (round_up) ? (final_result_fraction_extended + 30'b000000000000000000000000100000) : final_result_fraction_extended;

wire final_rounding = final_result_fraction_rounded[30];

wire [7:0] output_exponent = (final_rounding) ? (final_result_exponent + 1) : final_result_exponent;
wire [30:0] output_fraction = (final_rounding) ? (final_result_fraction_rounded >> 1) : final_result_fraction_rounded;

assign s = {final_result_sign, output_exponent, output_fraction[28:6]};

endmodule