//Write and read back the corner addresses and data patterns. The scoreboard compares the values
class test_i2c_data extends base_test;
    `uvm_component_utils(test_i2c_data)

    function new(string name, uvm_component parent);
        super.new(name,parent);
    endfunction

    task run_phase(uvm_phase phase);
        bit [7:0] addrs[] = {8'h00, 8'h01, 8'h7F, 8'h80, 8'hFE, 8'hFF};
        bit [7:0] values[] = {8'h00, 8'hFF, 8'h55, 8'hAA, 8'h01, 8'h80};
        bit [7:0] data;
        phase.raise_objection(this);
        wait_unreset();

        foreach(addrs[i]) begin
            foreach(values[j]) begin
                i2c_write(addrs[i], values[j]);
                i2c_read(addrs[i], data);
                release_sda();
            end
        end

        //Consecutive writes, and then consecutive reads: each register keeps its own value
        foreach(addrs[i]) i2c_write(addrs[i], 8'h11 + 2*i);
        foreach(addrs[i]) i2c_read(addrs[i], data);

        phase.drop_objection(this);
    endtask
endclass : test_i2c_data
