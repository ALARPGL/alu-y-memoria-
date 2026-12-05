-- ==================================================================
-- Archivo     : rw_96x8_sync_alarcon.vhd
-- Proyecto    : Microcontrolador de 8 bits - Alarcon
--               (LaMeres, cap. 13)
-- Descripcion : Memoria RAM (lectura/escritura) sincrona de 96 x 8.
--               Ocupa las direcciones x"80" a x"DF" (128 a 223).
--               write = '1' escribe, write = '0' lee.
-- ==================================================================

library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

entity ram_alarcon is
  port (address  : in  std_logic_vector(7 downto 0);
        data_in  : in  std_logic_vector(7 downto 0);
        write    : in  std_logic;
        clock    : in  std_logic;
        data_out : out std_logic_vector(7 downto 0));
end entity;

architecture ram_alarcon_arch of ram_alarcon is

  -- Arreglo de la RAM: el indice es la direccion real (128 a 223)
  type RW_type is array (128 to 223) of std_logic_vector(7 downto 0);

  -- Contenido de la RAM (empieza en ceros)
  signal RW : RW_type := (others => x"00");

  signal EN : std_logic;

begin

  -- La RAM solo responde a las direcciones 128 a 223
  enable : process (address)
  begin
    if ((to_integer(unsigned(address)) >= 128) and
        (to_integer(unsigned(address)) <= 223)) then
      EN <= '1';
    else
      EN <= '0';
    end if;
  end process;

  -- Escritura y lectura sincronas
  memory : process (clock)
  begin
    if (clock'event and clock = '1') then
      if (EN = '1' and write = '1') then
        RW(to_integer(unsigned(address))) <= data_in;    -- escribir
      elsif (EN = '1' and write = '0') then
        data_out <= RW(to_integer(unsigned(address)));   -- leer
      end if;
    end if;
  end process;

end architecture;