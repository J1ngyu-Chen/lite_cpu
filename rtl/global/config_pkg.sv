package config_pkg;
    parameter int ByteWidth = 8;

    // Architecture configuration.
    parameter int InstrWidth = 32;
    parameter int InstrBytes = InstrWidth / ByteWidth; 
    parameter int DataWidth = 32;
    parameter int DataBytes = DataWidth / ByteWidth;   
    parameter int PhysAddrWidth  = 32;


    parameter int DeviceIdWidth  = 1;
    parameter int LocalAddrWidth = 18;
    parameter int IBramAddrWidth = 16;
    parameter int DBramAddrWidth = 16;

    // ALU
    parameter int AluOpWidth = 4;

    // BRU
    parameter int BruOpWidth = 3;

    // LSU
    parameter int LsuOpWidth = 4;    

    // RegFile
    parameter int RegFileSize      = 32;
    parameter int RegFileAddrWidth = $clog2(RegFileSize);

    parameter int ShamtWidth = 5;
endpackage
