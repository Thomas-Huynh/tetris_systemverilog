module boardTest(input logic SW9, SW8, SW7, SW6, output logic [19:0][9:0] inputArray);
	
	always_comb begin
		if (SW9) begin
			inputArray = '0;
			inputArray[0][3:0] = 4'b1111;
		end
		else if (SW8) begin
			inputArray = '0;
			inputArray[1][3:0] = 4'b1111;
		end 
		else if (SW7) begin
			inputArray = '0;
			inputArray[2][3:0] = 4'b1111;
		end
		else if (SW6) begin
			inputArray = '0;
			inputArray[3][3:0] = 4'b1111;
		end else begin
			inputArray = '0;
		end
	end
	
endmodule