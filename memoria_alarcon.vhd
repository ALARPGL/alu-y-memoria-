-- ==================================================================
-- Archivo     : memory_alarcon.vhd
-- Proyecto    : Microcontrolador de 8 bits - Alarcon
--               (LaMeres, cap. 13, Ejemplo 13.10)
-- Descripcion : Sistema de memoria completo.
--
--   Mapa de memoria
--   x"00" - x"7F" : ROM  (programa)          rom_128x8_sync_alarcon
--   x"80" - x"DF" : RAM  (datos)             rw_96x8_sync_alarcon
--   x"E0" - x"EF" : 16 puertos de salida     port_out_00 ... port_out_15
--   x"F0" - x"FF" : 16 puertos de entrada    port_in_00  ... port_in_15
--
--   reset activo en bajo: con reset = '0' los puertos de salida
--   vuelven a x"00".
-- ==================================================================

library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

entity memoria_alarcon is
  port (address     : in  std_logic_vector(7 downto 0);
        data_in     : in  std_logic_vector(7 downto 0);
        write       : in  std_logic;
        port_in_00  : in  std_logic_vector(7 downto 0);
        port_in_01  : in  std_logic_vector(7 downto 0);
        port_in_02  : in  std_logic_vector(7 downto 0);
        port_in_03  : in  std_logic_vector(7 downto 0);
        port_in_04  : in  std_logic_vector(7 downto 0);
        port_in_05  : in  std_logic_vector(7 downto 0);
        port_in_06  : in  std_logic_vector(7 downto 0);
        port_in_07  : in  std_logic_vector(7 downto 0);
        port_in_08  : in  std_logic_vector(7 downto 0);
        port_in_09  : in  std_logic_vector(7 downto 0);
        port_in_10  : in  std_logic_vector(7 downto 0);
        port_in_11  : in  std_logic_vector(7 downto 0);
        port_in_12  : in  std_logic_vector(7 downto 0);
        port_in_13  : in  std_logic_vector(7 downto 0);
        port_in_14  : in  std_logic_vector(7 downto 0);
        port_in_15  : in  std_logic_vector(7 downto 0);
        clock       : in  std_logic;
        reset       : in  std_logic;
        data_out    : out std_logic_vector(7 downto 0);
        port_out_00 : out std_logic_vector(7 downto 0);
        port_out_01 : out std_logic_vector(7 downto 0);
        port_out_02 : out std_logic_vector(7 downto 0);
        port_out_03 : out std_logic_vector(7 downto 0);
        port_out_04 : out std_logic_vector(7 downto 0);
        port_out_05 : out std_logic_vector(7 downto 0);
        port_out_06 : out std_logic_vector(7 downto 0);
        port_out_07 : out std_logic_vector(7 downto 0);
        port_out_08 : out std_logic_vector(7 downto 0);
        port_out_09 : out std_logic_vector(7 downto 0);
        port_out_10 : out std_logic_vector(7 downto 0);
        port_out_11 : out std_logic_vector(7 downto 0);
        port_out_12 : out std_logic_vector(7 downto 0);
        port_out_13 : out std_logic_vector(7 downto 0);
        port_out_14 : out std_logic_vector(7 downto 0);
        port_out_15 : out std_logic_vector(7 downto 0));
end entity;

architecture memoria_alarcon_arch of memoria_alarcon is

  -- --------------------------------------------------------------
  -- Componentes (iguales a las entidades de cada archivo)
  -- --------------------------------------------------------------
  component rom_alarcon
    port (address  : in  std_logic_vector(7 downto 0);
          clock    : in  std_logic;
          data_out : out std_logic_vector(7 downto 0));
  end component;

  component ram_alarcon
    port (address  : in  std_logic_vector(7 downto 0);
          data_in  : in  std_logic_vector(7 downto 0);
          write    : in  std_logic;
          clock    : in  std_logic;
          data_out : out std_logic_vector(7 downto 0));
  end component;

  -- Salidas de la ROM y de la RAM
  signal rom_data_out : std_logic_vector(7 downto 0);
  signal rw_data_out  : std_logic_vector(7 downto 0);

begin

  -- --------------------------------------------------------------
  -- Instancias de la ROM y la RAM
  -- --------------------------------------------------------------
  U1 : rom_alarcon
    port map (address  => address,
              clock    => clock,
              data_out => rom_data_out);

  U2 : ram_alarcon
    port map (address  => address,
              data_in  => data_in,
              write    => write,
              clock    => clock,
              data_out => rw_data_out);

  -- --------------------------------------------------------------
  -- Puertos de salida: un registro de 8 bits por puerto, con reset
  -- --------------------------------------------------------------

  -- Puerto de salida 00: direccion x"E0"
  U3 : process (clock, reset)
  begin
    if (reset = '0') then
      port_out_00 <= x"00";
    elsif (clock'event and clock = '1') then
      if (address = x"E0" and write = '1') then
        port_out_00 <= data_in;
      end if;
    end if;
  end process;

  -- Puerto de salida 01: direccion x"E1"
  U4 : process (clock, reset)
  begin
    if (reset = '0') then
      port_out_01 <= x"00";
    elsif (clock'event and clock = '1') then
      if (address = x"E1" and write = '1') then
        port_out_01 <= data_in;
      end if;
    end if;
  end process;

  -- Puerto de salida 02: direccion x"E2"
  U5 : process (clock, reset)
  begin
    if (reset = '0') then
      port_out_02 <= x"00";
    elsif (clock'event and clock = '1') then
      if (address = x"E2" and write = '1') then
        port_out_02 <= data_in;
      end if;
    end if;
  end process;

  -- Puerto de salida 03: direccion x"E3"
  U6 : process (clock, reset)
  begin
    if (reset = '0') then
      port_out_03 <= x"00";
    elsif (clock'event and clock = '1') then
      if (address = x"E3" and write = '1') then
        port_out_03 <= data_in;
      end if;
    end if;
  end process;

  -- Puerto de salida 04: direccion x"E4"
  U7 : process (clock, reset)
  begin
    if (reset = '0') then
      port_out_04 <= x"00";
    elsif (clock'event and clock = '1') then
      if (address = x"E4" and write = '1') then
        port_out_04 <= data_in;
      end if;
    end if;
  end process;

  -- Puerto de salida 05: direccion x"E5"
  U8 : process (clock, reset)
  begin
    if (reset = '0') then
      port_out_05 <= x"00";
    elsif (clock'event and clock = '1') then
      if (address = x"E5" and write = '1') then
        port_out_05 <= data_in;
      end if;
    end if;
  end process;

  -- Puerto de salida 06: direccion x"E6"
  U9 : process (clock, reset)
  begin
    if (reset = '0') then
      port_out_06 <= x"00";
    elsif (clock'event and clock = '1') then
      if (address = x"E6" and write = '1') then
        port_out_06 <= data_in;
      end if;
    end if;
  end process;

  -- Puerto de salida 07: direccion x"E7"
  U10 : process (clock, reset)
  begin
    if (reset = '0') then
      port_out_07 <= x"00";
    elsif (clock'event and clock = '1') then
      if (address = x"E7" and write = '1') then
        port_out_07 <= data_in;
      end if;
    end if;
  end process;

  -- Puerto de salida 08: direccion x"E8"
  U11 : process (clock, reset)
  begin
    if (reset = '0') then
      port_out_08 <= x"00";
    elsif (clock'event and clock = '1') then
      if (address = x"E8" and write = '1') then
        port_out_08 <= data_in;
      end if;
    end if;
  end process;

  -- Puerto de salida 09: direccion x"E9"
  U12 : process (clock, reset)
  begin
    if (reset = '0') then
      port_out_09 <= x"00";
    elsif (clock'event and clock = '1') then
      if (address = x"E9" and write = '1') then
        port_out_09 <= data_in;
      end if;
    end if;
  end process;

  -- Puerto de salida 10: direccion x"EA"
  U13 : process (clock, reset)
  begin
    if (reset = '0') then
      port_out_10 <= x"00";
    elsif (clock'event and clock = '1') then
      if (address = x"EA" and write = '1') then
        port_out_10 <= data_in;
      end if;
    end if;
  end process;

  -- Puerto de salida 11: direccion x"EB"
  U14 : process (clock, reset)
  begin
    if (reset = '0') then
      port_out_11 <= x"00";
    elsif (clock'event and clock = '1') then
      if (address = x"EB" and write = '1') then
        port_out_11 <= data_in;
      end if;
    end if;
  end process;

  -- Puerto de salida 12: direccion x"EC"
  U15 : process (clock, reset)
  begin
    if (reset = '0') then
      port_out_12 <= x"00";
    elsif (clock'event and clock = '1') then
      if (address = x"EC" and write = '1') then
        port_out_12 <= data_in;
      end if;
    end if;
  end process;

  -- Puerto de salida 13: direccion x"ED"
  U16 : process (clock, reset)
  begin
    if (reset = '0') then
      port_out_13 <= x"00";
    elsif (clock'event and clock = '1') then
      if (address = x"ED" and write = '1') then
        port_out_13 <= data_in;
      end if;
    end if;
  end process;

  -- Puerto de salida 14: direccion x"EE"
  U17 : process (clock, reset)
  begin
    if (reset = '0') then
      port_out_14 <= x"00";
    elsif (clock'event and clock = '1') then
      if (address = x"EE" and write = '1') then
        port_out_14 <= data_in;
      end if;
    end if;
  end process;

  -- Puerto de salida 15: direccion x"EF"
  U18 : process (clock, reset)
  begin
    if (reset = '0') then
      port_out_15 <= x"00";
    elsif (clock'event and clock = '1') then
      if (address = x"EF" and write = '1') then
        port_out_15 <= data_in;
      end if;
    end if;
  end process;

  -- --------------------------------------------------------------
  -- Multiplexor de salida: escoge que dato sale por data_out
  -- segun la direccion
  -- --------------------------------------------------------------
  MUX1 : process (address, rom_data_out, rw_data_out,
                 port_in_00, port_in_01, port_in_02, port_in_03,
                 port_in_04, port_in_05, port_in_06, port_in_07,
                 port_in_08, port_in_09, port_in_10, port_in_11,
                 port_in_12, port_in_13, port_in_14, port_in_15)
  begin
    if ((to_integer(unsigned(address)) >= 0) and
        (to_integer(unsigned(address)) <= 127)) then
      data_out <= rom_data_out;
    elsif ((to_integer(unsigned(address)) >= 128) and
           (to_integer(unsigned(address)) <= 223)) then
      data_out <= rw_data_out;
    elsif (address = x"F0") then
      data_out <= port_in_00;
    elsif (address = x"F1") then
      data_out <= port_in_01;
    elsif (address = x"F2") then
      data_out <= port_in_02;
    elsif (address = x"F3") then
      data_out <= port_in_03;
    elsif (address = x"F4") then
      data_out <= port_in_04;
    elsif (address = x"F5") then
      data_out <= port_in_05;
    elsif (address = x"F6") then
      data_out <= port_in_06;
    elsif (address = x"F7") then
      data_out <= port_in_07;
    elsif (address = x"F8") then
      data_out <= port_in_08;
    elsif (address = x"F9") then
      data_out <= port_in_09;
    elsif (address = x"FA") then
      data_out <= port_in_10;
    elsif (address = x"FB") then
      data_out <= port_in_11;
    elsif (address = x"FC") then
      data_out <= port_in_12;
    elsif (address = x"FD") then
      data_out <= port_in_13;
    elsif (address = x"FE") then
      data_out <= port_in_14;
    elsif (address = x"FF") then
      data_out <= port_in_15;
    else
      data_out <= x"00";
    end if;
  end process;

end architecture;