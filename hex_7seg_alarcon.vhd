-- ==================================================================
-- Archivo     : hex_7seg_alarcon.vhd
-- Proyecto    : Microcontrolador de 8 bits - Alarcon
--               (estilo del Ejemplo 6.7 de LaMeres)
-- Descripcion : Decodificador de 4 bits (0 a F) a display de
--               7 segmentos. Los displays de la DE0 son activos en
--               BAJO: un segmento se enciende con '0'.
--
--   Hex_Out(6) = g   Hex_Out(5) = f   Hex_Out(4) = e   Hex_Out(3) = d
--   Hex_Out(2) = c   Hex_Out(1) = b   Hex_Out(0) = a
--
--          a
--        -----
--     f |     | b
--        --g--
--     e |     | c
--        -----
--          d
-- ==================================================================

library IEEE;
use IEEE.std_logic_1164.all;

entity hex_7seg_alarcon is
  port (Hex_In  : in  std_logic_vector(3 downto 0);
        Hex_Out : out std_logic_vector(6 downto 0));
end entity;

architecture hex_7seg_alarcon_arch of hex_7seg_alarcon is
begin

  --                  gfedcba
  with Hex_In select
    Hex_Out <= "1000000" when "0000",    -- 0
               "1111001" when "0001",    -- 1
               "0100100" when "0010",    -- 2
               "0110000" when "0011",    -- 3
               "0011001" when "0100",    -- 4
               "0010010" when "0101",    -- 5
               "0000010" when "0110",    -- 6
               "1111000" when "0111",    -- 7
               "0000000" when "1000",    -- 8
               "0010000" when "1001",    -- 9
               "0001000" when "1010",    -- A
               "0000011" when "1011",    -- b
               "1000110" when "1100",    -- C
               "0100001" when "1101",    -- d
               "0000110" when "1110",    -- E
               "0001110" when "1111",    -- F
               "1111111" when others;    -- apagado

end architecture;