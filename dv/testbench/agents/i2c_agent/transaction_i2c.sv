`ifndef _I2C_TR
`define _I2C_TR

class i2c_basic_tr extends uvm_sequence_item;
    rand bit [6:0] device_addr = 1;
    rand bit [7:0] addr;  //register address
    rand bit [7:0] data;  //register value
    rand bit read;        //1: read; 0: write

    //Cut frames
    rand int cut_bits;     //SCL pulses sent before cutting the frame. 0: complete frame
    rand bit cut_restart;  //1: cut by a new START; 0: cut by a STOP

    bit [2:0] ack;  //ACKs received (byte 3,2,1)

    //Extra SCL pulses after the last ACK and before the STOP
    int extra_bits = 0;
    bit extra_value = 1;

    constraint default_c {
        soft device_addr == 1;
        soft cut_bits == 0;
    }

    //The master can only cut the frame while the slave is not driving SDA.
    //The STOP or START adds one SCL pulse, so 25 bits would complete the data byte
    constraint cut_c {
        cut_bits inside {[0:24]};
        !(cut_bits inside {8, 17});
        read -> cut_bits <= 16;
    }

    `uvm_object_utils_begin(i2c_basic_tr)
        `uvm_field_int(device_addr, UVM_ALL_ON)
        `uvm_field_int(addr, UVM_ALL_ON)
        `uvm_field_int(data, UVM_ALL_ON)
        `uvm_field_int(read, UVM_ALL_ON)
        `uvm_field_int(cut_bits, UVM_ALL_ON)
        `uvm_field_int(cut_restart, UVM_ALL_ON)
        `uvm_field_int(ack, UVM_ALL_ON)
    `uvm_object_utils_end

    function new(string name="" );
        super.new(name);
    endfunction

endclass : i2c_basic_tr

`endif // _I2C_TR
