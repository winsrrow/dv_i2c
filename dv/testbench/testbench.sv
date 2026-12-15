import uvm_pkg::*;
`include "uvm_macros.svh"

`include "dut_if.sv"
`include "lib_test.sv"
`include "reg_mem_model.sv"
//`include "adc_dms_model.sv"

module top;
    //dut dif instance
    dut_if dif();

    //dut instance
    i2c_slave dut(
        .SDA(dif.sdata),
        .SCL(dif.sclk),
        .rst_n(dif.reset_n),
        .address(dif.address),  //chip_id
        .reg_addr(dif.reg_addr),
        .wr1rd0(dif.wr1rd0),
        .reg_wr_data(dif.reg_wr_data),
        .reg_rd_data(dif.reg_rd_data),
        .reg_req(dif.reg_req)
    );

    //registers behind the I2C slave
    reg_mem_model regs(
        .clk(dif.clk),
        .req(dif.reg_req),
        .wr_en(dif.wr1rd0),
        .addr(dif.reg_addr),
        .wr_data(dif.reg_wr_data),
        .rd_data(dif.reg_rd_data)
    );

    //clock, 2 ns period
    initial begin
        dif.clk = 0;
        forever #1ns dif.clk = ~dif.clk;
    end

    //reset
    initial begin
        dif.address = 1;
        dif.reset_n = 0;
        #100ns dif.reset_n = 1;
    end

    initial begin
        $dumpfile("dump.vcd"); $dumpvars;
        $shm_open("waves.shm");
        $shm_probe("ASM");
    end

    initial begin
        uvm_config_db#(virtual dut_if)::set(null, "*", "dut_if", dif);
        run_test(); //+UVM_TESTNAME=test_dummy
    end

endmodule : top
