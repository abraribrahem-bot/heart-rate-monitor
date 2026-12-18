library ieee;
use ieee.std_logic_1164.all;
use std.textio.all;

entity tb_heart_rate_monitor is
end entity;

architecture sim of tb_heart_rate_monitor is
    constant N : positive := 60;
    signal clk, rst, abnormal, done : std_logic := '0';
    signal hr : integer range 40 to 180;
    signal avg_hr, max_hr, min_hr, hrv : integer range 0 to 180;
begin
    clk <= not clk after 5 ns when done = '0' else '0';

    gen : entity work.hr_generator port map (clk, rst, hr);
    mon : entity work.hr_monitor generic map (N)
          port map (clk, rst, hr, abnormal, done, avg_hr, max_hr, min_hr, hrv);

    process
        file     f : text open write_mode is "heart_rate_data.csv";
        variable l : line;
    begin
        rst <= '1'; wait for 12 ns; rst <= '0';
        for i in 0 to N - 1 loop
            wait until rising_edge(clk);
            if abnormal = '1' then
                report "Time: " & integer'image(i) & "s, HR: " & integer'image(hr)
                       & " BPM - Abnormal Rate Detected!";
            else
                report "Time: " & integer'image(i) & "s, HR: " & integer'image(hr) & " BPM";
            end if;
            write(l, i); write(l, string'(","));
            write(l, hr); writeline(f, l);
        end loop;
        if done /= '1' then wait until done = '1'; end if;
        report "Average HR: " & integer'image(avg_hr) & " BPM";
        report "Max HR: "     & integer'image(max_hr) & " BPM";
        report "Min HR: "     & integer'image(min_hr) & " BPM";
        report "HRV (avg diff): " & integer'image(hrv) & " BPM";
        report "Data saved to heart_rate_data.csv";
        wait;
    end process;
end architecture;
