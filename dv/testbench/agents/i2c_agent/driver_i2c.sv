`ifndef _I2C_DRV
`define _I2C_DRV

class i2c_driver extends uvm_driver #(i2c_basic_tr);
    `uvm_component_utils(i2c_driver)

    virtual dut_if dut_vif;
    i2c_cfg cfg;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction : new

    function void connect_phase(uvm_phase phase);
        assert(uvm_config_db#(virtual dut_if)::get(this, "", "dut_if", dut_vif));
    endfunction

    task run_phase(uvm_phase phase);
        set_sda(1);
        set_scl(1);
        forever begin
            seq_item_port.get_next_item(req);
            if(req.cut_bits > 0) send_cut(req);
            else send(req);
            seq_item_port.item_done();
        end
    endtask : run_phase

    local task send(i2c_basic_tr tr);
        logic [2:0] ack = '1;
        logic unused;

        set_start();
        set_byte({tr.device_addr[6:0], tr.read ? !cfg.write_bit : cfg.write_bit});
        get_ack(ack[0]);
        set_byte(tr.addr);
        get_ack(ack[1]);
        if(tr.read) begin
            get_byte(tr.data);
            set_ack(0);   //the master does not acknowledge the last byte it reads
        end else begin
            set_byte(tr.data);
            get_ack(ack[2]);
        end
        repeat(tr.extra_bits) clock_bit(tr.extra_value, unused);
        set_stop();

        tr.ack = ack;
    endtask

    //Send only the first bits of the frame
    local task send_cut(i2c_basic_tr tr);
        logic unused;
        logic [26:0] frame = {tr.device_addr, tr.read ? !cfg.write_bit : cfg.write_bit, 1'b1,
                              tr.addr, 1'b1, tr.data, 1'b1};

        set_start();
        for(int i = 0; i < tr.cut_bits; i++) clock_bit(frame[26-i], unused);
        if(tr.cut_restart) begin
            //Release the bus. The next START comes without a STOP
            set_sda(1);
            wait_quarter();
            set_scl(1);
            wait_quarter();
        end else begin
            set_stop();
        end
    endtask

    //Open-drain lines: drive 0 or release
    local function void set_sda(logic v);
        dut_vif.sda_val = 0;
        dut_vif.sda_drive = !v;
    endfunction

    local function void set_scl(logic v);
        dut_vif.scl_val = 0;
        dut_vif.scl_drive = !v;
    endfunction

    local task wait_quarter();
        #(cfg.period_ns * 1ns / 4);
    endtask

    //One SCL pulse. SDA changes and is sampled away from the SCL edges
    local task clock_bit(input logic out, output logic in);
        set_sda(out);
        wait_quarter();
        set_scl(1);
        wait_quarter();
        in = dut_vif.sdata;
        wait_quarter();
        set_scl(0);
        wait_quarter();
    endtask

    local task set_start();
        sda_free_chk: assert(dut_vif.sdata === 1)
            else `uvm_error(get_name(), "SDA is held low before START")
        set_sda(0);
        wait_quarter();
        set_scl(0);
        wait_quarter();
    endtask

    local task set_stop();
        set_sda(0);
        wait_quarter();
        set_scl(1);
        wait_quarter();
        set_sda(1);
        repeat(2) wait_quarter();
    endtask

    local task set_byte(logic [7:0] b);
        logic unused;
        for(int i = 7; i >= 0; i--) clock_bit(b[i], unused);
    endtask

    local task get_byte(output bit [7:0] b);
        logic [7:0] value;
        for(int i = 7; i >= 0; i--) clock_bit(1, value[i]);
        b = value;
    endtask

    local task get_ack(output logic ack);
        logic sda;
        clock_bit(1, sda);
        ack = (sda === 0);
    endtask

    local task set_ack(logic ack = 1);
        logic unused;
        clock_bit(!ack, unused);
    endtask

endclass: i2c_driver

`endif // _I2C_DRV
