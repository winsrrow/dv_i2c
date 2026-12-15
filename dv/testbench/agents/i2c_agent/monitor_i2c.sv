`ifndef _I2C_MON
`define _I2C_MON

class i2c_monitor extends uvm_monitor;
    `uvm_component_utils(i2c_monitor)

    uvm_analysis_port #(i2c_basic_tr) port;
    virtual dut_if dut_vif;
    i2c_cfg cfg;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction : new

    function void build_phase(uvm_phase phase);
        port = new("port", this);
    endfunction : build_phase

    function void connect_phase(uvm_phase phase);
        assert(uvm_config_db#(virtual dut_if)::get(this, "", "dut_if", dut_vif));
    endfunction

    task run_phase(uvm_phase phase);
        bit restart = 0;

        forever begin
            logic [26:0] frame;
            int bits = 0;

            if(!restart) @(negedge dut_vif.sdata iff dut_vif.sclk === 1);  //start condition
            restart = 0;

            //The frame ends when it is complete, or when a STOP or a new START cuts it
            fork
                while(bits < 27) begin
                    @(posedge dut_vif.sclk);
                    frame[26-bits] = dut_vif.sdata;
                    bits++;
                end
                @(posedge dut_vif.sdata iff dut_vif.sclk === 1);
                begin
                    @(negedge dut_vif.sdata iff dut_vif.sclk === 1);
                    restart = 1;
                end
            join_any
            disable fork;

            if(bits > 1) publish(frame, bits, restart);
        end
    endtask : run_phase

    //Frame: device address (7), R/W, ACK, register address (8), ACK, data (8), ACK
    local function void publish(logic [26:0] frame, int bits, bit restart);
        i2c_basic_tr tr = i2c_basic_tr::type_id::create("tr");
        tr.device_addr = frame[26:20];
        tr.read = (frame[19] != cfg.write_bit);
        tr.addr = frame[17:10];
        tr.data = frame[8:1];
        tr.ack = {!frame[0], !frame[9], !frame[18]};

        if(bits < 27) begin
            tr.cut_bits = bits - 1;  //the last SCL pulse belongs to the STOP or START
            tr.cut_restart = restart;
            `uvm_info(get_name(), $sformatf("Frame cut after %0d bits", tr.cut_bits), UVM_LOW)
        end else begin
            `uvm_info(get_name(), $sformatf("%s device=0x%02h addr=0x%02h data=0x%02h", tr.read ? "READ " : "WRITE", tr.device_addr, tr.addr, tr.data), UVM_LOW)
        end
        port.write(tr);
    endfunction

endclass: i2c_monitor

`endif // _I2C_MON
