//The slave ignores the frames sent to other devices, and answers to the next frame sent to it
class test_i2c_other_device extends base_test;
    `uvm_component_utils(test_i2c_other_device)

    function new(string name, uvm_component parent);
        super.new(name,parent);
    endfunction

    task run_phase(uvm_phase phase);
        bit [6:0] devices[] = {7'h00, 7'h02, 7'h03, 7'h41, 7'h7F};
        bit [7:0] data;
        phase.raise_objection(this);
        wait_unreset();

        foreach(devices[i]) begin
            for(int read = 0; read < 2; read++) begin
                i2c_basic_tr tr = i2c_basic_tr::type_id::create("tr");
                tr.device_addr = devices[i];
                tr.addr = 8'h01;  //same value as the address of the DUT
                tr.data = 8'h3C;
                tr.read = read;
                i2c_send(tr);
                no_ack_chk: assert(tr.ack[1:0] === 0)
                    else `uvm_error(get_name(), $sformatf("ACK to device 0x%02h", devices[i]))

                i2c_write(8'h02, 8'hA5);
                i2c_read(8'h02, data);
                recover_chk: assert(data === 8'hA5)
                    else `uvm_error(get_name(), $sformatf("Read 0x%02h after a frame to device 0x%02h, expected 0xa5", data, devices[i]))
                reset_dut();  //start each case from a known state
            end
        end

        phase.drop_objection(this);
    endtask
endclass : test_i2c_other_device
