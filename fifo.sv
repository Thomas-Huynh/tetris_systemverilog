/* FIFO buffer FWFT implementation for specified data and address
 * bus widths based on internal register file and FIFO controller.
 * Inputs: 1-bit rd removes head of buffer and 1-bit wr writes
 * w_data to the tail of the buffer.
 * Outputs: 1-bit empty and full indicate the status of the buffer
 * and r_data holds the value of the head of the buffer (unless empty).
 
 Parameters:
    - DATA_WIDTH: integer, defines data bus width for read/write operations (default 24)
    - ADDR_WIDTH: integer, defines FIFO depth as 2^ADDR_WIDTH (default 8)
 Functionality:
    - The module instantiates a fifo_ctrl for managing read/write addresses
    - A reg_file provides the storage array for FIFO data
    - The write enable (w_en) allows writes only if the FIFO is not full,
      or if a simultaneous read and write occur in the same clock cycle
    - Implements circular addressing using the control unit
 */
module fifo #(parameter DATA_WIDTH=24, ADDR_WIDTH=8)
            (clk, reset, rd, wr, empty, full, w_data, r_data);
	// ports and all that
	input  logic clk, reset, rd, wr;
	output logic empty, full;
	input  logic [DATA_WIDTH-1:0] w_data;
	output logic [DATA_WIDTH-1:0] r_data;
	
	// INTERNAL signal declarations
	logic [ADDR_WIDTH-1:0] w_addr, r_addr;
	logic w_en;
	
	// enable write only when FIFO is not full
	// or if reading and writing simultaneously
	assign w_en = wr & (~full | rd);
	
	// instantiate FIFO controller and register file
	/* 
    Submodule: fifo_ctrl
    Description:
        - Manages the read and write address pointers
        - Controls empty and full status signals
        - Implements circular queue logic using ADDR_WIDTH-bit addressing
    Port connections:
        - clk, reset, rd, wr, empty, full, w_addr, r_addr are connected by name using .*
    */ // formats tight or what
	fifo_ctrl #(ADDR_WIDTH) c_unit (.*);
	
	 /* 
    Submodule: reg_file
    Description:
        - Provides data storage for FIFO using a register array
        - Supports separate read (r_addr) and write (w_addr) ports
        - Writes occur when w_en=1
        - Outputs the word at the read address (r_data) continuously for FWFT behavior
    Port connections:
        - clk, w_en, w_addr, r_addr, w_data, r_data connected via .*
    */
	reg_file #(DATA_WIDTH, ADDR_WIDTH) r_unit (.*);
	
endmodule  // fifo