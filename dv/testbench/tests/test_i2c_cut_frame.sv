//The slave recovers from a frame cut by a STOP or by a new START
class test_i2c_cut_frame extends base_test;
    `uvm_component_utils(test_i2c_cut_frame)

    function new(string name, uvm_component parent);
        super.new(name,parent);
    endfunction

    task run_phase(uvm_phase phase);
        int cuts[] = {3, 7, 9, 12, 18, 22};
        bit [7:0] data;
        phase.raise_objection(this);
        wait_unreset();

        foreach(cuts[i]) begin
            for(int restart = 0; restart < 2; restart++) begin
                i2c_basic_tr tr = i2c_basic_tr::type_id::create("tr");
                tr.addr = 8'h02;
                tr.data = 8'h3C;
                tr.cut_bits = cuts[i];
                tr.cut_restart = restart;
                i2c_send(tr);

                i2c_write(8'h02, 8'hA5);
                i2c_read(8'h02, data);
                recover_chk: assert(data === 8'hA5)
                    else `uvm_error(get_name(), $sformatf("Read 0x%02h after a frame cut at bit %0d (%s), expected 0xa5",
                                                          data, cuts[i], restart ? "START" : "STOP"))
                reset_dut();  //start each case from a known state
            end
        end

        phase.drop_objection(this);
    endtask
endclass : test_i2c_cut_frame
