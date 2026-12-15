`ifndef _DUT_IF
`define _DUT_IF

interface dut_if();
    logic clk;      //chip clock
    logic reset_n;  //chip reset

    //register side of the I2C slave
    logic [6:0] address;  //chip_id
    logic [7:0] reg_addr;
    logic wr1rd0;

    logic [7:0] reg_wr_data;
    logic [7:0] reg_rd_data;
    logic reg_req;

    tri1 sclk;
    tri1 sdata; //be aware with inout signals. It is an opendrain that must be driven by someone continiuously

    //internal variables to manage inout signals
    logic sda_drive; //I2C interface. data
    logic scl_drive; //I2C interface. clock

    logic sda_val;
    logic scl_val;

    //glue logic
    assign sdata = sda_drive ? sda_val : 'z;
    assign sclk = scl_drive ? scl_val : 'z;

    //The register outputs do not move during reset
    reset_chk: assert property (@(posedge clk) !reset_n |-> {reg_req, wr1rd0, reg_addr, reg_wr_data} === '0)
        else `uvm_error("dut_if", "Register outputs are not 0 during reset")

    //A register request does not change while it is active
    req_stable_chk: assert property (@(posedge clk) disable iff(!reset_n)
                                     reg_req && $past(reg_req) |-> $stable({wr1rd0, reg_addr, reg_wr_data}))
        else `uvm_error("dut_if", "Register request changed while active")

    //There are no unknown values in the request
    req_known_chk: assert property (@(posedge clk) disable iff(!reset_n)
                                    reg_req !== 0 |-> !$isunknown({reg_req, wr1rd0, reg_addr}))
        else `uvm_error("dut_if", "Unknown value in the register request")

    //The I2C lines never carry unknown values
    bus_known_chk: assert property (@(posedge clk) disable iff(!reset_n) !$isunknown({sclk, sdata}))
        else `uvm_error("dut_if", "Unknown value in SCL or SDA")

endinterface

`endif // _DUT_IF
