module muxtwo(out,a,b,sl);

	input a,b,sl;//sl默认低电平
	output out;
	reg out;
		always@(sl,a,b)
		if(!sl) out = a; //s1 ==0 out = a
		else out = b;

endmodule