//Reset between frames and in the middle of a frame
class test_i2c_reset extends base_test;
    `uvm_component_utils(test_i2c_reset)

    function new(string name, uvm_component parent);
        super.new(name,parent);
    endfunction

    task run_phase(uvm_phase phase);
        int cuts[] = {4, 12, 18, 22};
        bit [7:0] data;
        phase.raise_objection(this);
        wait_unreset();

        i2c_write(8'h02, 8'hA5);
        reset_dut();
        i2c_read(8'h02, data);

        foreach(cuts[i]) begin
            i2c_basic_tr tr = i2c_basic_tr::type_id::create("tr");
            tr.addr = 8'h02;
            tr.data = 8'h3C;
            tr.cut_bits = cuts[i];
            tr.cut_restart = 1;  //the frame is still open when the reset arrives
            i2c_send(tr);
            reset_dut();

            i2c_write(8'h02, 8'h11 + 2*i);
            i2c_read(8'h02, data);
            recover_chk: assert(data === 8'h11 + 2*i)
                else `uvm_error(get_name(), $sformatf("Read 0x%02h after a reset at bit %0d", data, cuts[i]))
        end

        phase.drop_objection(this);
    endtask
endclass : test_i2c_reset
