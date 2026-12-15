# OTU2_Interface
A verilog HDL code base for OTU2 (10.709 Gb/s Optical Transport Network) Interface. The code base contains all functions of OTU2, including SERDES (reuse XIlinx GT IP cores), byte sychronizer, (De)Scrambler (De)FEC. 

OTU2_Interface/
├── OTU_ports.v.v                    
    └── button_reset_debouncer.vhd
    └── clk_wiz_0.xci   
    └── vio_ctrl_2.xci 
    └── fifo_generator_11.xci   
    └── OTU2_Ports.v            
        └── GT_Port.v   
            └── GT_Port.v 
            └── VIO_RST_OTU_Ports.xci
            └── gtwizard_ultrascale_0.xci  
            └── gtwizard_ultrascale_1.xci   
            └── GT_Port3.xci    
            └── GT_Port2.xci 
        └── OTU_Interface.v  
            └── RX_Word_Aligner.v
                └── reset_synchronizer.v
                └── data_slip.v
            └── DeScrambler_new.sv
                └── LFSR_GEN.sv
            └── ODU_De_shaper.v
            └── DeFEC_top.v
                └── rs_decoder.xci
            └── ila_1.xci
            └── ODU2_Shaper.v
            └── Scrambler_new.sv
                └── LFSR_GEN.sv
            └── FEC_top.v
                └── rs_encoder.xci


On going...
