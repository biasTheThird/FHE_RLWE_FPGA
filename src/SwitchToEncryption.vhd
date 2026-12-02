library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity SwitchToEncryption is
  Port (
    sw        : in  std_logic_vector(15 downto 0);
    CLK100MHZ : in  std_logic;
    RsTx      : out std_logic := '1'
  );
end SwitchToEncryption;

architecture Behavioral of SwitchToEncryption is

    
    type digitBytesType is array (0 to 4) of std_logic_vector(7 downto 0);
    signal digitBytes : digitBytesType := (others => "00110000");

   
    type transmitterStateType is (IDLE, START, DATA, STOP);
    signal transmitterState : transmitterStateType := IDLE;

    signal baudCounter : integer range 0 to 10416 := 0;     
    signal txByte      : std_logic_vector(7 downto 0) := (others => '0');
    signal bitIndex    : integer range 0 to 7 := 0;
    
    
    signal num1 : integer range 0 to 15 := 0;
    signal num2 : integer range 0 to 15 := 0;
    signal privateX : integer range 0 to 15 := 0;
    signal privateC : integer range 0 to 15 := 0;

    
    signal charIndex   : integer range 0 to 6 := 6;

    
    signal secCounter  : integer range 0 to 99999999 := 0;

begin

    
    process(sw)
    
    
        
        
        --variable check2 : integer range 0 to 9;
    begin
    
    num1 <= 0;
    num2 <= 0;
    privateX <= 0;
    privateC <= 0;
        
        for k in 0 to 3 loop
            if sw(k) = '1' then
                num1 <= num1 + 2**k;
            end if;
        end loop;
        
        for k in 4 to 7 loop
            if sw(k) = '1' then
                num2 <= num2 + 2**(k-4);
            end if;
        end loop;
        
        for k in 8 to 11 loop
            if sw(k) = '1' then
                privateX <= privateX + 2**(k-8);
            end if;
        end loop;
        
        for k in 12 to 15 loop
            if sw(k) = '1' then
                privateC <= privateC + 2**(k-12);
            end if;
        end loop; --turning switches into integers
        
        

--        for j in 0 to 4 loop
--            check2 := (num1 / 10**j) mod 10;
--            digitBytes(j) <= std_logic_vector(to_unsigned(check2 + 48, 8));
--        end loop;
    end process;

    
    process(CLK100MHZ)
    begin
        if rising_edge(CLK100MHZ) then

           
            if secCounter = 99999999 then
                secCounter <= 0;
            else
                secCounter <= secCounter + 1;
            end if;

            
            if baudCounter = 10416 then
                baudCounter <= 0;
            else
                baudCounter <= baudCounter + 1;
            end if;

            case transmitterState is

                when IDLE =>
                    RsTx <= '1';
                    if charIndex <= 4 then
                        txByte <= digitBytes(4 - charIndex);
                        baudCounter <= 0;               
                        transmitterState <= START;
                    elsif charIndex = 5 then
                        txByte <= "00001010";           -- newline
                        baudCounter <= 0;
                        transmitterState <= START;
                    else
                        
                        if secCounter = 99999999 then
                            charIndex <= 0;
                        end if;
                    end if;

                when START =>
                    RsTx <= '0';
                    if baudCounter = 10416 then
                        bitIndex <= 0;
                        transmitterState <= DATA;
                    end if;

                when DATA =>
                    RsTx <= txByte(bitIndex);
                    if baudCounter = 10416 then
                        if bitIndex = 7 then
                            transmitterState <= STOP;
                        else
                            bitIndex <= bitIndex + 1;
                        end if;
                    end if;

                when STOP =>
                    RsTx <= '1';
                    if baudCounter = 10416 then
                        charIndex <= charIndex + 1;    
                        transmitterState <= IDLE;
                    end if;

            end case;
        end if;
    end process;

end Behavioral;