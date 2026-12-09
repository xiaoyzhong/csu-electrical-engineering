module frequency_multiplier  (
    input wire clk,       
    input wire rst,       
    output wire out_clk   
);

    reg toggle;           

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            toggle <= 1'b0;  // 复位时清零
        end else begin
            toggle <= ~toggle;  // 每次输入时钟上升沿时切换状态
        end
    end

    assign out_clk = clk ^ toggle;  // 通过异或操作生成二倍频

endmodule
