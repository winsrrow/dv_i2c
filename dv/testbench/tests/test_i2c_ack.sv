//The slave acknowledges each byte it receives
class test_i2c_ack extends base_test;
    `uvm_component_utils(test_i2c_ack)

    function new(string name, uvm_component parent);
        super.new(name,parent);
    endfunction

    task run_phase(uvm_phase phase);
        i2c_basic_tr tr;
        phase.raise_objection(this);
        wait_unreset();

        tr = i2c_basic_tr::type_id::create("tr");
        tr.addr = 8'h02;
        tr.data = 8'hA5;
        tr.read = 0;
        i2c_send(tr);
        wr_ack_chk: assert(tr.ack === 3'b111)
            else `uvm_error(get_name(), $sformatf("Write: ACKs (byte 3,2,1) %b, expected 111", tr.ack))

        tr = i2c_basic_tr::type_id::create("tr");
        tr.addr = 8'h02;
        tr.read = 1;
        i2c_send(tr);
        rd_ack_chk: assert(tr.ack[1:0] === 2'b11)
            else `uvm_error(get_name(), $sformatf("Read: ACKs (byte 2,1) %b, expected 11", tr.ack[1:0]))

        phase.drop_objection(this);
    endtask
endclass : test_i2c_ack
