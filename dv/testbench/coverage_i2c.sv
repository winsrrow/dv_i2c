`ifndef _I2C_COV
`define _I2C_COV

class i2c_coverage extends uvm_subscriber #(i2c_basic_tr);
    `uvm_component_utils(i2c_coverage)

    i2c_cfg cfg;
    i2c_basic_tr tr;

    //Complete frames
    covergroup frame_cg;
        op_cp: coverpoint tr.read {
            bins write = {0};
            bins read = {1};
            bins sequences[] = (0, 1 => 0, 1);
        }
        device_cp: coverpoint tr.device_addr {
            bins dut = {1};
            bins other = {0, [2:127]};
        }
        addr_cp: coverpoint tr.addr {
            bins first = {0};
            bins low = {[1:127]};
            bins high = {[128:254]};
            bins last = {255};
        }
        data_cp: coverpoint tr.data {
            bins zeros = {8'h00};
            bins ones = {8'hFF};
            bins alternate = {8'h55, 8'hAA};
            bins others = default;
        }
        parity_cp: coverpoint tr.data[0] {
            bins even = {0};
            bins odd = {1};
        }
        period_cp: coverpoint cfg.period_ns {
            bins standard = {10000};
            bins fast = {2500};
            bins fast_plus = {1000};
            bins high_speed = {300};
        }
        rw_cp: coverpoint tr.read;
        rw_x_device: cross rw_cp, device_cp;
        rw_x_addr: cross rw_cp, addr_cp;
        rw_x_data: cross rw_cp, data_cp;
        rw_x_parity: cross rw_cp, parity_cp;
        rw_x_period: cross rw_cp, period_cp;
    endgroup

    //Frames cut before their end
    covergroup cut_cg;
        byte_cp: coverpoint tr.cut_bits {
            bins device = {[1:9]};
            bins addr = {[10:18]};
            bins data = {[19:24]};
        }
        end_cp: coverpoint tr.cut_restart {
            bins stop = {0};
            bins restart = {1};
        }
        byte_x_end: cross byte_cp, end_cp;
    endgroup

    function new(string name, uvm_component parent);
        super.new(name, parent);
        frame_cg = new();
        cut_cg = new();
    endfunction : new

    function void write(i2c_basic_tr t);
        tr = t;
        if(tr.cut_bits > 0) cut_cg.sample();
        else frame_cg.sample();
    endfunction : write

endclass : i2c_coverage

`endif // _I2C_COV
