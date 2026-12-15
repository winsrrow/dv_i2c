//Random valid frames mixed with cut frames and frames to other devices
class test_i2c_random_err extends base_test;
    `uvm_component_utils(test_i2c_random_err)

    function new(string name, uvm_component parent);
        super.new(name,parent);
    endfunction

    task run_phase(uvm_phase phase);
        bit [7:0] written[$];
        phase.raise_objection(this);
        wait_unreset();

        repeat(100) begin
            i2c_basic_tr tr = i2c_basic_tr::type_id::create("tr");
            tr.default_c.constraint_mode(0);  //allow cut frames and other devices
            tr_rand_chk: assert(tr.randomize() with {
                device_addr dist {1 := 80, [0:127] :/ 20};
                cut_bits dist {0 := 80, [1:24] :/ 20};
                read -> addr inside {written};
            });
            if(!tr.read && tr.cut_bits == 0 && tr.device_addr == 1) written.push_back(tr.addr);

            i2c_send(tr);
            release_sda();
        end

        phase.drop_objection(this);
    endtask
endclass : test_i2c_random_err
