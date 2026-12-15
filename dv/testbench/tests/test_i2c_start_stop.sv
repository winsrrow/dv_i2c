//START and STOP conditions out of a normal frame: STOP without START, START followed by STOP and repeated START
class test_i2c_start_stop extends base_test;
    `uvm_component_utils(test_i2c_start_stop)

    function new(string name, uvm_component parent);
        super.new(name,parent);
    endfunction

    task bus_wait();
        #(env.i2c_agt.cfg.period_ns * 1ns / 4);
    endtask

    task bus_sda(bit v);
        env.dut_vif.sda_val = 0;
        env.dut_vif.sda_drive = !v;
    endtask

    task bus_scl(bit v);
        env.dut_vif.scl_val = 0;
        env.dut_vif.scl_drive = !v;
    endtask

    task bus_start();
        bus_sda(0);
        bus_wait();
        bus_scl(0);
        bus_wait();
    endtask

    task bus_stop();
        bus_sda(0);
        bus_wait();
        bus_scl(1);
        bus_wait();
        bus_sda(1);
        repeat(2) bus_wait();
    endtask

    task bus_restart();
        bus_sda(1);
        bus_wait();
        bus_scl(1);
        bus_wait();
    endtask

    task check_recover(string what);
        bit [7:0] data;
        i2c_write(8'h02, 8'hA5);
        i2c_read(8'h02, data);
        recover_chk: assert(data === 8'hA5)
            else `uvm_error(get_name(), $sformatf("Read 0x%02h after %s, expected 0xa5", data, what))
        reset_dut();
    endtask

    task run_phase(uvm_phase phase);
        phase.raise_objection(this);
        wait_unreset();

        bus_scl(0);
        bus_wait();
        bus_stop();
        check_recover("a STOP without START");

        bus_start();
        bus_stop();
        check_recover("a START followed by a STOP");

        bus_start();
        bus_restart();
        bus_start();
        bus_stop();
        check_recover("a repeated START");

        repeat(3) begin
            bus_start();
            bus_stop();
        end
        check_recover("consecutive START and STOP pairs");

        phase.drop_objection(this);
    endtask
endclass : test_i2c_start_stop
