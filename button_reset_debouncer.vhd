----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 
-- Design Name: 
-- Module Name: button_reset_debouncer - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: 
-- 
-- Dependencies: 
-- 
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments:
-- 
----------------------------------------------------------------------------------


library ieee;
use ieee.Std_Logic_1164.all;


entity button_reset_debouncer is
	generic (
		-- Debounce time is clock period * DEBOUNCE_COUNT
		DEBOUNCE_COUNT : integer 
	);
    port ( 
		CLK : in Std_Logic;
        RST_IN_N : in Std_Logic;
        BUTTON_IN : in Std_Logic;
        RST_OUT : out Std_Logic
	);
end button_reset_debouncer;

architecture Behavioral of button_reset_debouncer is

	-- Signals for button debouncing
	signal button_meta : Std_Logic;
	signal button_reg : Std_Logic;
	signal button_ctr : integer range 0 to DEBOUNCE_COUNT;

begin

	-- Debounce circuit for reset button.
	process(CLK)
	begin
		if rising_edge(CLK) then
			button_meta <= BUTTON_IN;
			button_reg <= button_meta;
			
			if RST_IN_N = '0' then
				RST_OUT <= '1';
				button_ctr <= 0;
			else
				if button_reg = '0' then
					button_ctr <= 0;
					RST_OUT <= '1';
				elsif button_ctr = DEBOUNCE_COUNT-1 then
					RST_OUT <= '0';
				else
					button_ctr <= button_ctr + 1;
				end if;
			end if;
		end if;
	end process;


end Behavioral;
