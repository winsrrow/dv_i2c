`include "agent_i2c.sv"
`include "scoreboard_i2c.sv"
`include "coverage_i2c.sv"

class environment extends uvm_env;
    `uvm_component_utils(environment)

    //agents
    i2c_agent i2c_agt;

    i2c_scoreboard sb;
    i2c_coverage cov;

    virtual dut_if dut_vif;

    function new(string name, uvm_component parent);
        super.new(name,parent);
    endfunction

    function void build_phase(uvm_phase phase);
        i2c_agt = i2c_agent::type_id::create("i2c_agt", this);
        sb = i2c_scoreboard::type_id::create("sb", this);
        cov = i2c_coverage::type_id::create("cov", this);
    endfunction

    function void connect_phase(uvm_phase phase);
        assert(uvm_config_db#(virtual dut_if)::get(this, "", "dut_if", dut_vif));
        i2c_agt.monitor.port.connect(sb.imp);
        i2c_agt.monitor.port.connect(cov.analysis_export);
        cov.cfg = i2c_agt.cfg;
    endfunction

endclass : environment
