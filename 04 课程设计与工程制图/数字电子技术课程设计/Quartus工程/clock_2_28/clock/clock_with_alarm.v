module clock_with_alarm (
    input wire clk,          // 1Hz时钟输入
    input wire reset,        // 异步复位输入
    input wire [5:0] set_hour, // 设置的闹钟小时（0-23）
    input wire [5:0] set_minute, // 设置的闹钟分钟（0-59）
    output reg [5:0] hour,   // 当前小时
    output reg [5:0] minute, // 当前分钟
    output reg [5:0] second, // 当前秒
    output reg alarm_trigger // 闹钟触发信号
);
 
    // 时钟更新逻辑
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            second <= 6'd0;
            minute <= 6'd0;
            hour <= 6'd0;
            alarm_trigger <= 1'b0;
        end else begin
            // 秒计数器
            second <= second + 1;
            if (second == 6'd59) begin
				 second <= 6'd0;
                // 分计数器
                minute <= minute + 1;
                if (minute == 6'd59) begin
                    minute <= 6'd0;
                    // 时计数器
                    hour <= hour + 1;
                    if (hour == 6'd23) begin
                        hour <= 6'd0;
                    end
                end
            end
            
            // 闹钟功能实现
            if ((hour == set_hour) && (minute == set_minute) && (second == 6'd0)) begin
                alarm_trigger <= 1'b1; // 触发闹钟
            end else begin
                alarm_trigger <= 1'b0;
            end
        end
    end
 
endmodule