
module matrix_mult (
    input clk,                
    input rst,                
    input wrt_en,             
    input  signed [7:0] din,  
    output reg signed [16:0] dout  

);


parameter IDLE = 2'b00, LOADING = 2'b01,WAIT=2'b11, OUTPUTTING = 2'b10;
reg [1:0] state;


reg [5:0] load_counter;    
reg [3:0] output_counter;   


reg  [7:0] A [0:15];
reg  [7:0] B [0:15];


wire [1:0] i = output_counter[3:2];  
wire [1:0] j = output_counter[1:0];  


wire signed [15:0] prod0, prod1, prod2, prod3;
wallace8x8 mult0 (.x(A[i*4 + 0]), .y(B[ j]), .p(prod0));
wallace8x8 mult1 (.x(A[i*4 + 1]), .y(B[4 + j]), .p(prod1));
wallace8x8 mult2 (.x(A[i*4 + 2]), .y(B[8 + j]), .p(prod2));
wallace8x8 mult3 (.x(A[i*4 + 3]), .y(B[12 + j]), .p(prod3));


wire signed [16:0] sum = prod0 + prod1 + prod2 + prod3;

// Debug output

integer idx;
// State machine and logic
always @(posedge clk) begin
    if (rst) begin
        state <= IDLE;
        load_counter <= 0;
        output_counter <= 0;
        dout <= 0;
        
        for (idx = 0; idx < 16; idx = idx + 1) begin
            A[idx] <= 0;
            B[idx] <= 0;
        end
    end else begin
        case (state)
            IDLE: begin
                if (wrt_en) begin
                    state <= LOADING;
                    load_counter <= 0;
                end
            end
            
            LOADING: begin
                if (wrt_en) begin
                    if (load_counter < 16) begin
                        A[load_counter] <= din;
                    end else if (load_counter < 32) begin
                        B[load_counter - 16] <= din;
                    end
                    load_counter <= load_counter + 1;
                end
                if (load_counter == 31) begin
                    state <= WAIT;
                    
                end
            end
             WAIT: begin
                // One cycle wait so registers settle before output starts
                output_counter <= 0;
                state <= OUTPUTTING;
            end
            OUTPUTTING: begin
             
                dout <= sum;
                output_counter <= output_counter + 1;
                if (output_counter == 15) begin
                    state <= IDLE;
                end
            end
            
            default: state <= IDLE;
        endcase
    end
end
endmodule




    
