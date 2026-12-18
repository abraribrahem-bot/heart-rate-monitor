library ieee;
use ieee.std_logic_1164.all;

-- Monitor: abnormal detection + avg / max / min / HRV over N samples
entity hr_monitor is
    generic (N_SAMPLES : positive := 60);
    port (
        clk      : in  std_logic;
        rst      : in  std_logic;
        hr_in    : in  integer range 40 to 180;
        abnormal : out std_logic;
        done     : out std_logic;
        avg_hr   : out integer range 0 to 180;
        max_hr   : out integer range 0 to 180;
        min_hr   : out integer range 0 to 180;
        hrv      : out integer range 0 to 180   -- avg |diff| between consecutive samples
    );
end entity;

architecture rtl of hr_monitor is
    constant LOW  : integer := 60;
    constant HIGH : integer := 100;

    signal count   : integer range 0 to N_SAMPLES       := 0;
    signal sum     : integer range 0 to 180 * N_SAMPLES := 0;
    signal diffsum : integer range 0 to 140 * N_SAMPLES := 0;
    signal prev    : integer range 40 to 180            := 40;
    signal mx      : integer range 40 to 180            := 40;
    signal mn      : integer range 40 to 180            := 180;
begin
    assert N_SAMPLES > 1
        report "N_SAMPLES must be > 1 (HRV divides by N_SAMPLES - 1)"
        severity failure;

    abnormal <= '1' when (hr_in < LOW or hr_in > HIGH) else '0';

    process (clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then
                count <= 0; sum <= 0; diffsum <= 0;
                prev  <= 40; mx <= 40; mn <= 180;
            elsif count < N_SAMPLES then
                count <= count + 1;
                sum   <= sum + hr_in;
                if count = 0 then
                    -- first sample initialises max/min, no diff yet
                    mx <= hr_in;
                    mn <= hr_in;
                else
                    if hr_in > mx then mx <= hr_in; end if;
                    if hr_in < mn then mn <= hr_in; end if;
                    diffsum <= diffsum + abs(hr_in - prev);
                end if;
                prev <= hr_in;
            end if;
        end if;
    end process;

    done   <= '1' when count = N_SAMPLES else '0';
    -- rounded division instead of truncation
    avg_hr <= (sum + N_SAMPLES / 2) / N_SAMPLES;
    max_hr <= mx;
    min_hr <= mn;
    hrv    <= (diffsum + (N_SAMPLES - 1) / 2) / (N_SAMPLES - 1);
end architecture;
