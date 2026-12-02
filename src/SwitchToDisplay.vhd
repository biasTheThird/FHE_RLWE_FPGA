----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 10/13/2026 02:13:24 PM
-- Design Name: 
-- Module Name: SwitchToDisplay - Behavioral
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


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity SwitchToDisplay is
  Port ( 
    sw : in std_logic_vector(3 downto 0);
    seg : out std_logic_vector (6 downto 0);
    an : out std_logic_vector (3 downto 0);
    dp : out std_logic;
    
    CLK100MHZ : in std_logic
    
  );
    
end SwitchToDisplay;

architecture Behavioral of SwitchToDisplay is

    

    function segDecode (d: integer range 0 to 9) return std_logic_vector is --reversed so that 0 is leftmost (a)
    
    
    
    begin
    
    case d is
        
        when 0 => 
            
           
            return "1000000";
        when 1 => 
            
            return "1111001";
        when 2 => 
            
            return "0100100";
        when 3 => 
            
            return "0110000";
        when 4 => 
            
            return "0011001";
        when 5 => 
            
            return "0010010";
        when 6 => 
            
            return "0000010";
        when 7 => 
            
            return "1111000";
        when 8 => 
            
            return "0000000";
        when 9 => 
            
            return "0010000";
        
         
        when others =>
            return "1111111";
        
        end case;
        
    end function;

    type segArrayType is array (0 to 3) of std_logic_vector(6 downto 0); 
    signal segArray : segArrayType;
    
    signal tickCounter : integer range 0 to 99999 := 0;
    signal digitCounter : integer range 0 to 3 := 0;
    

begin

    dp <= '1';

    process(sw)
        
    variable total : integer range 0 to 15;
    variable check1 : integer range 0 to 15;
    variable check2 : integer range 0 to 9;
    
    
    
    
    
        
    begin
        total := 0; 
        if sw(0) = '1' then
            total := total + 2**0;
        end if;
        if sw(1) = '1' then
            total := total + 2**1;
        end if;
        if sw(2) = '1' then
            total := total + 2**2;
        end if;
        if sw(3) = '1' then
            total := total + 2**3;
        end if;
        
        
        --checking if it is greater than 9 and if so, by how much
        --while (divisor /= 0) and (check1 / divisor > 0)  loop
        for j in 0 to 3 loop
            check1 := total;
            --while (check1 > divisor) loop
--                for k in 1 to 4 loop
                
--                    check2 := check1 mod divisor**k;
--                    if check2 < 10 then
--                        exit;
--                    elsif (divisor**k) > check2 then
--                        exit;
--                    end if;
                    
--                end loop;
            --end loop;
--                if (divisor > check1) then
--                    check2 := check1 / (divisor/10);
                        
--                end if;

                
                check2 := check1 mod 10**(j+1);
                
                
                
--                while check2 > 9 loop
--                    check2 := check1 / (divisor**(i));
                    
--                    i:= i + 1;
--                end loop;
                --if (j > 0) then
                    check2 := check2 / (10**(j));
                --end if;

                segArray(j) <= segDecode(check2);
                
                --check1  := check1 mod divisor;   strip off the digit js used
                --divisor := divisor * 10;
            
        end loop;
        
        
        
    end process;
    
    process (CLK100MHZ)
    
    
    
    begin
    
    
    
    
    
    if rising_edge(CLK100MHZ) then
    
        
        
        an <= "1111";
        seg <= "1111111";
        
        
        an(digitCounter) <= '0';
        seg <= segArray(digitCounter);
            
            
            
        
        tickCounter <= tickCounter + 1;
        
        if (tickCounter = 99999) then
            tickCounter <= 0;
            if (digitCounter = 3) then
                digitCounter <= 0;
            else
                digitCounter <= digitCounter + 1;
            end if;
        end if;
     
    
    end if;
    
    
    
    
    
    end process;
    

end Behavioral;
