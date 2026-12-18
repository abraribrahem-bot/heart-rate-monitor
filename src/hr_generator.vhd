library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- Heart rate generator: LFSR-based pseudo-random BPM (mean ~80, std ~11)
-- The LFSR advances 16 steps per clock, so every sample gets 16 fresh bits
entity hr_generator is
    port (
        clk    : in  std_logic;
        rst    : in  std_logic;
        hr_out : out integer range 40 to 180
    );
end entity;

architecture rtl of hr_generator is
    signal lfsr : std_logic_vector(15 downto 0) := x"ACE1";
begin
    process (clk)
        variable v  : std_logic_vector(15 downto 0);
        variable fb : std_logic;
    begin
        if rising_edge(clk) then
            if rst = '1' then
                lfsr <= x"ACE1";
            else
                v := lfsr;
                for k in 1 to 16 loop
                    fb := v(15) xor v(13) xor v(12) xor v(10);
                    v  := v(14 downto 0) & fb;
                end loop;
                lfsr <= v;
            end if;
        end if;
    end process;

    -- sum of four 4-bit values (0..60), scaled x1.25 and +42 -> range 42..117, mean ~80
    process (lfsr)
        variable s : integer range 0 to 60;
    begin
        s := to_integer(unsigned(lfsr(3 downto 0)))
           + to_integer(unsigned(lfsr(7 downto 4)))
           + to_integer(unsigned(lfsr(11 downto 8)))
           + to_integer(unsigned(lfsr(15 downto 12)));
        hr_out <= 42 + (s * 5) / 4;
    end process;
end architecture;
