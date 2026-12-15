//Write and read at the SCL frequency of each I2C mode
class test_i2c_freq extends base_test;
    `uvm_component_utils(test_i2c_freq)

    function new(string name, uvm_component parent);
        super.new(name,parent);
    endfunction

    task run_phase(uvm_phase phase);
        int periods[] = {10000, 2500, 1000, 300};
        bit [7:0] data;
        phase.raise_objection(this);
        wait_unreset();

        foreach(periods[i]) begin
            env.i2c_agt.cfg.period_ns = periods[i];
            i2c_write(8'h02, 8'hA5 + 2*i);
            i2c_read(8'h02, data);
            freq_chk: assert(data === 8'hA5 + 2*i)
                else `uvm_error(get_name(), $sformatf("Read 0x%02h with a period of %0d ns", data, periods[i]))
        end

        phase.drop_objection(this);
    endtask
endclass : test_i2c_freq
