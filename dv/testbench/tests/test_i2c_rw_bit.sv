//R/W bit as in the specification: 0 is a write and 1 is a read
class test_i2c_rw_bit extends base_test;
    `uvm_component_utils(test_i2c_rw_bit)

    function new(string name, uvm_component parent);
        super.new(name,parent);
    endfunction

    task run_phase(uvm_phase phase);
        bit [7:0] data;
        phase.raise_objection(this);
        wait_unreset();

        env.i2c_agt.cfg.write_bit = 0;
        i2c_write(8'h02, 8'hA5);
        release_sda();
        i2c_read(8'h02, data);

        phase.drop_objection(this);
    endtask
endclass : test_i2c_rw_bit
