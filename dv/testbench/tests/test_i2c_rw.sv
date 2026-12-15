//Write a register through I2C and read it back
class test_i2c_rw extends base_test;
    `uvm_component_utils(test_i2c_rw)

    function new(string name, uvm_component parent);
        super.new(name,parent);
    endfunction

    task run_phase(uvm_phase phase);
        byte data;
        phase.raise_objection(this);
        wait_unreset();

        i2c_write(8'h02, 8'hA5);
        i2c_read(8'h02, data);
        if(data !== byte'(8'hA5))
            `uvm_error(get_name(), $sformatf("Read 0x%02h, expected 0xa5", data))

        phase.drop_objection(this);
    endtask
endclass : test_i2c_rw
