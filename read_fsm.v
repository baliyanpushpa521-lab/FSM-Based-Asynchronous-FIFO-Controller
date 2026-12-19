module read_fsm (
    input  wire       clkB,
    input  wire       rst,           
    input  wire       empty,         
    input  wire [7:0] rd_data,       
    output wire       rd_en,         
    output reg  [7:0] captured_data, 
    output reg        error_flag,    
    output reg [31:0] match_count,   
    output reg [31:0] err_count      
);

    localparam S_IDLE = 1'b0;
    localparam S_READ = 1'b1;

    reg       state;
    reg [1:0] exp_cnt;   
    reg       rd_valid;  
  
    always @(posedge clkB or posedge rst) begin
        if (rst)
            state <= S_IDLE;
        else
            state <= S_READ;
    end

   
    assign rd_en = (state == S_READ) && !empty;

    always @(posedge clkB or posedge rst) begin
        if (rst) begin
            rd_valid      <= 1'b0;
            captured_data <= 8'h00;
            exp_cnt       <= 2'd0;
            error_flag    <= 1'b0;
            match_count   <= 32'd0;
            err_count     <= 32'd0;
        end else begin
            rd_valid <= rd_en;

            if (rd_valid) begin
                captured_data <= rd_data;
                if (rd_data == {6'd0, exp_cnt}) begin
                    error_flag  <= 1'b0;
                    match_count <= match_count + 32'd1;
                end else begin
                    error_flag  <= 1'b1;
                    err_count   <= err_count + 32'd1;
                end
                exp_cnt <= exp_cnt + 2'd1; // Wraps 3 -> 0
            end
        end
    end

endmodule