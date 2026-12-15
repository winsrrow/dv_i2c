`ifndef _I2C_SB
`define _I2C_SB

//Compare each I2C frame with the request that the DUT makes to the registers
class i2c_scoreboard extends uvm_scoreboard;
    `uvm_component_utils(i2c_scoreboard)

    uvm_analysis_imp #(i2c_basic_tr, i2c_scoreboard) imp;
    virtual dut_if dut_vif;

    bit [7:0] mem [256];       //expected register values
    i2c_basic_tr requests[$];  //requests not matched with a frame yet

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction : new

    function void build_phase(uvm_phase phase);
        imp = new("imp", this);
    endfunction : build_phase

    function void connect_phase(uvm_phase phase);
        assert(uvm_config_db#(virtual dut_if)::get(this, "", "dut_if", dut_vif));
    endfunction : connect_phase

    task run_phase(uvm_phase phase);
        forever begin
            i2c_basic_tr request;
            @(posedge dut_vif.reg_req);
            @(posedge dut_vif.clk);
            request = i2c_basic_tr::type_id::create("request");
            request.read = !dut_vif.wr1rd0;
            request.addr = dut_vif.reg_addr;
            request.data = dut_vif.reg_wr_data;
            requests.push_back(request);
        end
    endtask : run_phase

    function void write(i2c_basic_tr tr);
        if(tr.cut_bits > 0 || tr.device_addr != dut_vif.address) begin
            no_request_chk: assert(requests.size() == 0)
                else `uvm_error(get_name(), "Register request in a frame that the DUT must ignore")
        end else begin
            check_request(tr);
        end
        requests.delete();
    endfunction : write

    local function void check_request(i2c_basic_tr tr);
        one_request_chk: assert(requests.size() == 1)
            else `uvm_error(get_name(), $sformatf("%0d register requests, expected 1", requests.size()))

        if(requests.size() > 0) begin
            request_chk: assert(requests[0].read == tr.read && requests[0].addr == tr.addr)
                else `uvm_error(get_name(), $sformatf("Request read=%b addr=0x%02h, expected read=%b addr=0x%02h",
                                                      requests[0].read, requests[0].addr, tr.read, tr.addr))
            if(!tr.read)
                wr_data_chk: assert(requests[0].data == tr.data)
                    else `uvm_error(get_name(), $sformatf("Request data=0x%02h, expected 0x%02h", requests[0].data, tr.data))
        end

        if(tr.read)
            rd_data_chk: assert(tr.data == mem[tr.addr])
                else `uvm_error(get_name(), $sformatf("Read 0x%02h from 0x%02h, expected 0x%02h", tr.data, tr.addr, mem[tr.addr]))
        else
            mem[tr.addr] = tr.data;
    endfunction : check_request

    function void check_phase(uvm_phase phase);
        pending_chk: assert(requests.size() == 0)
            else `uvm_error(get_name(), "Register request without an I2C frame")
    endfunction : check_phase

endclass : i2c_scoreboard

`endif // _I2C_SB
