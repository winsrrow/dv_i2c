//Random writes and reads at random frequencies. The scoreboard compares the values
class test_i2c_random extends base_test;
    `uvm_component_utils(test_i2c_random)

    function new(string name, uvm_component parent);
        super.new(name,parent);
    endfunction

    task run_phase(uvm_phase phase);
        bit [7:0] written[$];
        phase.raise_objection(this);
        wait_unreset();

        repeat(100) begin
            i2c_basic_tr tr = i2c_basic_tr::type_id::create("tr");
            cfg_rand_chk: assert(env.i2c_agt.cfg.randomize() with { period_ns < 10000; });  //the slowest mode takes too long
            //Read only the registers written before
            tr_rand_chk: assert(tr.randomize() with { read -> addr inside {written}; });
            if(!tr.read) written.push_back(tr.addr);

            i2c_send(tr);
            release_sda();
        end

        phase.drop_objection(this);
    endtask
endclass : test_i2c_random
