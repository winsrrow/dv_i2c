`include "environment.sv"

class base_test extends uvm_test;
    `uvm_component_utils(base_test)
    environment env;

    function new(string name, uvm_component parent);
        super.new(name,parent);
    endfunction

    function void build_phase(uvm_phase phase);
        env = environment::type_id::create("env", this);
    endfunction

    task automatic wait_unreset();
        @(posedge env.dut_vif.reset_n);
    endtask

    task i2c_write(bit [7:0] addr, bit [7:0] data);
        i2c_basic_seq seq = i2c_basic_seq::type_id::create("seq");
        seq.addr = addr;
        seq.data = data;
        seq.read = 0;
        seq.start(env.i2c_agt.m_seqr);
    endtask

    task i2c_read(bit [7:0] addr, output bit [7:0] data);
        i2c_basic_seq seq = i2c_basic_seq::type_id::create("seq");
        seq.addr = addr;
        seq.read = 1;
        seq.start(env.i2c_agt.m_seqr);
        data = seq.data;
    endtask

    task i2c_send(i2c_basic_tr tr);
        i2c_item_seq seq = i2c_item_seq::type_id::create("seq");
        seq.tr = tr;
        seq.start(env.i2c_agt.m_seqr);
    endtask

    task reset_dut();
        env.dut_vif.reset_n = 0;
        #100ns;
        env.dut_vif.reset_n = 1;
        #100ns;
    endtask

    //The DUT keeps SDA low after reading an even value, and only a reset releases it.
    //test_i2c_sda_release checks that bug; the other tests use this task to go on
    task release_sda();
        if(env.dut_vif.sdata === 0) reset_dut();
    endtask

    //Finish with an error code if there are UVM errors, so that the regression reports FAIL
    function void final_phase(uvm_phase phase);
        uvm_report_server svr = uvm_report_server::get_server();
        if(svr.get_severity_count(UVM_ERROR) + svr.get_severity_count(UVM_FATAL) > 0) begin
            svr.report_summarize();
            $fatal(1, "Test failed");
        end
    endfunction

endclass
