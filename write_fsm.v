module write_fsm (
    input  wire       clkA,
    input  wire       rst,     
    input  wire       full,     
    output wire       wr_en,    
    output wire [7:0] wr_data   
);

    localparam S_IDLE  = 1'b0;
    localparam S_WRITE = 1'b1;

    reg       state;
    reg [1:0] pattern_cnt; 

    always @(posedge clkA or posedge rst) begin
        if (rst)
            state <= S_IDLE;
        else
            state <= S_WRITE;
    end

    assign wr_en   = (state == S_WRITE) && !full;
    assign wr_data = {6'd0, pattern_cnt}; 

    always @(posedge clkA or posedge rst) begin
        if (rst) begin
            pattern_cnt <= 2'd0;
        end else if (wr_en) begin
            pattern_cnt <= pattern_cnt + 2'd1; 
        end
    end

endmodule