//Register memory connected to the register side of the I2C slave
module reg_mem_model(
    input clk,
    input req,
    input wr_en,
    input [7:0] addr,
    input [7:0] wr_data,
    output [7:0] rd_data
);
    logic [7:0] mem [256] = '{default: 0};  //it keeps its values during reset

    always @(posedge clk)
        if(req && wr_en) mem[addr] <= wr_data;

    assign rd_data = mem[addr];

endmodule : reg_mem_model
