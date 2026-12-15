`ifndef _I2C_AGT
`define _I2C_AGT

`include "cfg_i2c.sv"
`include "transaction_i2c.sv"
`include "seq_i2c.sv"
`include "monitor_i2c.sv"
`include "driver_i2c.sv"

class i2c_agent extends uvm_agent;
    `uvm_component_utils(i2c_agent)

    i2c_cfg cfg;
    i2c_driver driver;
    i2c_monitor monitor;
    uvm_sequencer#(i2c_basic_tr) m_seqr;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction : new

    function void build_phase(uvm_phase phase);
        if(!uvm_config_db#(i2c_cfg)::get(this, "", "cfg", cfg))
            cfg = i2c_cfg::type_id::create("cfg");
        driver = i2c_driver::type_id::create("driver", this);
        monitor = i2c_monitor::type_id::create("monitor", this);
        m_seqr = uvm_sequencer#(i2c_basic_tr)::type_id::create("m_seqr", this);
    endfunction : build_phase

    function void connect_phase(uvm_phase phase);
        driver.cfg = cfg;
        monitor.cfg = cfg;
        driver.seq_item_port.connect(m_seqr.seq_item_export);
    endfunction : connect_phase

endclass : i2c_agent

`endif  // _I2C_AGT
