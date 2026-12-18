# Simulate with GHDL:  make        -> build + run, writes build/heart_rate_data.csv
#                      make wave   -> also dump build/wave.vcd (open in GTKWave)
#                      make clean
STD   = 08
TOP   = tb_heart_rate_monitor
SRC   = src/hr_generator.vhd src/hr_monitor.vhd tb/$(TOP).vhd
BUILD = build

.PHONY: all run wave clean
all: run

$(BUILD)/.analysed: $(SRC)
	mkdir -p $(BUILD)
	ghdl -a --std=$(STD) --workdir=$(BUILD) $(SRC)
	ghdl -e --std=$(STD) --workdir=$(BUILD) $(TOP)
	touch $@

run: $(BUILD)/.analysed
	cd $(BUILD) && ghdl -r --std=$(STD) --workdir=. $(TOP)

wave: $(BUILD)/.analysed
	cd $(BUILD) && ghdl -r --std=$(STD) --workdir=. $(TOP) --vcd=wave.vcd

clean:
	rm -rf $(BUILD)
