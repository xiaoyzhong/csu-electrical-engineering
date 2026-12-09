module week_counter (
    input wire clk,        // 时钟信号
    input wire reset,      // 复位信号
    output reg QA, QB, QC, QD  // 四位二进制输出
);

    // 定义状态
    reg [3:0] state;

    // 状态编码
    localparam S1 = 4'b0001; // 1
    localparam S2 = 4'b0010; // 2
    localparam S3 = 4'b0011; // 3
    localparam S4 = 4'b0100; // 4
    localparam S5 = 4'b0101; // 5
    localparam S6 = 4'b0110; // 6
    localparam S8 = 4'b1000; // 8

    // 状态转移逻辑
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            state <= S1;  // 复位时回到初始状态
        end else begin
            case (state)
                S1: state <= S2;
                S2: state <= S3;
                S3: state <= S4;
                S4: state <= S5;
                S5: state <= S6;
                S6: state <= S8;
                S8: state <= S1;
                default: state <= S1; // 默认回到初始状态
            endcase
        end
    end

    // 输出逻辑
    always @(state) begin
        {QA, QB, QC, QD} = state;
    end

endmodule