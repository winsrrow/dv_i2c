`ifndef _I2C_CFG
`define _I2C_CFG

class i2c_cfg extends uvm_object;
    rand int period_ns = 1000;  //SCL period
    bit write_bit = 1;          //R/W bit value in a write. The spec says 0, but the RTL expects 1

    //Standard, Fast, Fast plus and High speed modes
    constraint period_c { period_ns inside {10000, 2500, 1000, 300}; }

    `uvm_object_utils(i2c_cfg)

    function new(string name = "i2c_cfg");
        super.new(name);
    endfunction

endclass : i2c_cfg

`endif // _I2C_CFG
