//The slave releases SDA after a read, whatever the last bit is
class test_i2c_sda_release extends base_test;
    `uvm_component_utils(test_i2c_sda_release)

    function new(string name, uvm_component parent);
        super.new(name,parent);
    endfunction

    task run_phase(uvm_phase phase);
        bit [7:0] values[] = {8'hA5, 8'h5A};
        bit [7:0] data;
        phase.raise_objection(this);
        wait_unreset();

        foreach(values[i]) begin
            i2c_write(8'h02, values[i]);
            i2c_read(8'h02, data);
            sda_release_chk: assert(env.dut_vif.sdata === 1)
                else `uvm_error(get_name(), $sformatf("SDA is held low after reading 0x%02h", values[i]))
        end

        phase.drop_objection(this);
    endtask
endclass : test_i2c_sda_release
