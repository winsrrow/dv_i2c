//The slave ignores the SCL pulses that come after a complete frame and before the STOP
class test_i2c_length extends base_test;
    `uvm_component_utils(test_i2c_length)

    function new(string name, uvm_component parent);
        super.new(name,parent);
    endfunction

    task run_phase(uvm_phase phase);
        int extras[] = {1, 3, 8, 9, 16};
        bit [7:0] data;
        phase.raise_objection(this);
        wait_unreset();

        foreach(extras[i]) begin
            for(int value = 0; value < 2; value++) begin
                for(int read = 0; read < 2; read++) begin
                    i2c_basic_tr tr = i2c_basic_tr::type_id::create("tr");
                    tr.addr = 8'h02;
                    tr.data = 8'h11 + 2*i;
                    tr.read = read;
                    tr.extra_bits = extras[i];
                    tr.extra_value = value;
                    i2c_send(tr);
                end

                i2c_write(8'h02, 8'h31 + 2*i);
                i2c_read(8'h02, data);
                length_chk: assert(data === 8'h31 + 2*i)
                    else `uvm_error(get_name(), $sformatf("Read 0x%02h after %0d extra pulses with SDA=%0d, expected 0x%02h",
                                                          data, extras[i], value, 8'h31 + 2*i))
                reset_dut();
            end
        end

        phase.drop_objection(this);
    endtask
endclass : test_i2c_length
