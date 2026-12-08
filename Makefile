IVERILOG ?= iverilog
VVP ?= vvp
YOSYS ?= yosys
OUT ?= out
CASE ?= overlap-before-reuse
TOP ?= capture_tap
RTL ?= rtl/capture_tap.v

.PHONY: trace synth

trace:
	mkdir -p $(OUT)
	$(IVERILOG) -g2005 -Wall -s capture_tb -o $(OUT)/capture.vvp tb/capture_tb.v
	$(VVP) $(OUT)/capture.vvp +input=captures/$(CASE).dat +wave=$(OUT)/$(CASE).vcd

synth:
	mkdir -p $(OUT)
	$(YOSYS) -Q -T -p 'read_verilog $(RTL); hierarchy -check -top $(TOP); proc; select -assert-none t:$$dlatch t:$$adlatch t:$$dlatchsr; synth -top $(TOP); check -assert; stat; write_json $(OUT)/$(TOP).json' > $(OUT)/$(TOP).synth.log
	grep -E 'Found and reported 0 problems|Number of cells:' $(OUT)/$(TOP).synth.log | tail -n 3

.PHONY: memory
memory:
	mkdir -p $(OUT)
	$(IVERILOG) -g2005 -Wall -s sram_timing_tb -o $(OUT)/sram.vvp tb/single_port_sram.v tb/sram-timing-tb.v
	$(VVP) $(OUT)/sram.vvp +case=0 +wave=$(OUT)/sram-linear.vcd
	$(VVP) $(OUT)/sram.vvp +case=1 +wave=$(OUT)/sram-overlap.vcd
