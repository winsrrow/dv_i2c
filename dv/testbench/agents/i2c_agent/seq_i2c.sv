`ifndef _I2C_SEQ
`define _I2C_SEQ

`include "transaction_i2c.sv"

//Single register access
class i2c_basic_seq extends uvm_sequence#(i2c_basic_tr);
    bit [7:0] addr;
    bit [7:0] data;  //value to write, or value read
    bit read;

    `uvm_object_utils(i2c_basic_seq)

    function new(string name = "i2c_basic_seq");
        super.new(name);
    endfunction

    virtual task body();
        req = i2c_basic_tr::type_id::create("req");
        start_item(req);
        req.addr = addr;
        req.data = data;
        req.read = read;
        finish_item(req);
        data = req.data;
    endtask : body
endclass : i2c_basic_seq

//Send a transaction already filled or randomized by the test
class i2c_item_seq extends uvm_sequence#(i2c_basic_tr);
    i2c_basic_tr tr;

    `uvm_object_utils(i2c_item_seq)

    function new(string name = "i2c_item_seq");
        super.new(name);
    endfunction

    virtual task body();
        start_item(tr);
        finish_item(tr);
    endtask : body
endclass : i2c_item_seq

`endif // _I2C_SEQ
