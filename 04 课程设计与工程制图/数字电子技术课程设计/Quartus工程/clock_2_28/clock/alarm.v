module alarm(
input wire clk,
input wire reset,

input wire set_hour_h1,
input wire set_hour_h2,
input wire set_hour_h3,
input wire set_hour_h4,

input wire set_hour_l1,
input wire set_hour_l2,
input wire set_hour_l3,
input wire set_hour_l4,

input wire set_minute_h1,
input wire set_minute_h2,
input wire set_minute_h3,
input wire set_minute_h4,

input wire set_minute_l1,
input wire set_minute_l2,
input wire set_minute_l3,
input wire set_minute_l4,

input wire hour_h1,
input wire hour_h2,
input wire hour_h3,
input wire hour_h4,

input wire hour_l1,
input wire hour_l2,
input wire hour_l3,
input wire hour_l4,

input wire minute_h1,
input wire minute_h2,
input wire minute_h3,
input wire minute_h4,

input wire minute_l1,
input wire minute_l2,
input wire minute_l3,
input wire minute_l4,

output reg alarm_trigger // 闹钟触发信号
);

// Concatenate the binary inputs to form the alarm time and current time
    wire [3:0] set_hour_h = {set_hour_h4, set_hour_h3, set_hour_h2, set_hour_h1};
	 wire [3:0] set_hour_l = {set_hour_l4, set_hour_l3, set_hour_l2, set_hour_l1};
	 
	 
    wire [3:0] set_minute_h = {set_minute_h4, set_minute_h3, set_minute_h2, set_minute_h1};
	 wire [3:0] set_minute_l = {set_minute_l4, set_minute_l3, set_minute_l2, set_minute_l1};

    wire [3:0] current_hour_h = {hour_h4, hour_h3, hour_h2, hour_h1};
	 wire [3:0] current_hour_l = {hour_l4, hour_l3, hour_l2, hour_l1};

    wire [3:0] current_minute_h = {minute_h4, minute_h3, minute_h2, minute_h1};
    wire [3:0] current_minute_l = {minute_l4, minute_l3, minute_l2, minute_l1};
	 
	 
 reg [3:0] counter; // 4-bit counter (can count up to 15)
 
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            alarm_trigger <= 1'b0; // Reset the alarm trigger
            counter <= 4'b0;       // Reset the counter
        end else begin
            // Compare the current time with the alarm time
            if (current_hour_h == set_hour_h && current_minute_h == set_minute_h && current_hour_l == set_hour_l && current_minute_l == set_minute_l) begin
                alarm_trigger <= 1'b1; // Trigger the alarm
                counter <= 4'd10;      // Load the counter with 10
            end 
				
				else if (counter > 0) 
				begin
                counter <= counter - 1; // Decrement the counter
            end 
				
				else if(counter == 0)
				begin
					alarm_trigger <= 1'b0;
				end
				else 
				begin
                alarm_trigger <= 1'b0; // Turn off the alarm when counter reaches 0
            end
        end
    end


endmodule