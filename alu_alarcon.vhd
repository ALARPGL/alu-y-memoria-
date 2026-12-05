-- ==================================================================
-- Archivo     : alu_alarcon.vhd
-- Proyecto    : Microcontrolador de 8 bits - Alarcon
--               (LaMeres, cap. 13)
-- Descripcion : ALU de 8 bits con banderas NZVC.
--
--   ALU_Sel   Operacion
--   000       Result = A + B
--   001       Result = A - B
--   010       Result = A and B
--   011       Result = A or B
--   100       Result = A + 1
--   101       Result = A - 1
--   110, 111  sin operacion: Result = x"00", NZVC = "0000"
--
--   NZVC(3) = N : negativo (bit 7 del resultado)
--   NZVC(2) = Z : cero (resultado = x"00")
--   NZVC(1) = V : desbordamiento con signo (complemento a 2)
--   NZVC(0) = C : acarreo en sumas; PRESTAMO en restas
--                 (C = 1 cuando A < B sin signo, o cuando A = 0 en A-1)
--   En AND y OR: V = 0 y C = 0.
-- ==================================================================

library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

entity alu_alarcon is
  port (A       : in  std_logic_vector(7 downto 0);
        B       : in  std_logic_vector(7 downto 0);
        ALU_Sel : in  std_logic_vector(2 downto 0);
        NZVC    : out std_logic_vector(3 downto 0);
        Result  : out std_logic_vector(7 downto 0));
end entity;

architecture alu_alarcon_arch of alu_alarcon is
begin

  ALU_PROCESS : process (A, B, ALU_Sel)
    -- Resultado de 9 bits: el bit 8 es el acarreo o el prestamo
    variable Sum_uns : unsigned(8 downto 0);
  begin

    -- ------------------------------------------------------------
    if (ALU_Sel = "000") then                       -- SUMA A + B
    -- ------------------------------------------------------------
      Sum_uns := unsigned('0' & A) + unsigned('0' & B);
      Result  <= std_logic_vector(Sum_uns(7 downto 0));
      -- N
      NZVC(3) <= Sum_uns(7);
      -- Z
      if (Sum_uns(7 downto 0) = x"00") then
        NZVC(2) <= '1';
      else
        NZVC(2) <= '0';
      end if;
      -- V: positivo + positivo = negativo, o negativo + negativo = positivo
      if ((A(7) = '0' and B(7) = '0' and Sum_uns(7) = '1') or
          (A(7) = '1' and B(7) = '1' and Sum_uns(7) = '0')) then
        NZVC(1) <= '1';
      else
        NZVC(1) <= '0';
      end if;
      -- C: acarreo
      NZVC(0) <= Sum_uns(8);

    -- ------------------------------------------------------------
    elsif (ALU_Sel = "001") then                    -- RESTA A - B
    -- ------------------------------------------------------------
      Sum_uns := unsigned('0' & A) - unsigned('0' & B);
      Result  <= std_logic_vector(Sum_uns(7 downto 0));
      -- N
      NZVC(3) <= Sum_uns(7);
      -- Z
      if (Sum_uns(7 downto 0) = x"00") then
        NZVC(2) <= '1';
      else
        NZVC(2) <= '0';
      end if;
      -- V: positivo - negativo = negativo, o negativo - positivo = positivo
      if ((A(7) = '0' and B(7) = '1' and Sum_uns(7) = '1') or
          (A(7) = '1' and B(7) = '0' and Sum_uns(7) = '0')) then
        NZVC(1) <= '1';
      else
        NZVC(1) <= '0';
      end if;
      -- C: prestamo (el bit 8 queda en 1 cuando A < B)
      NZVC(0) <= Sum_uns(8);

    -- ------------------------------------------------------------
    elsif (ALU_Sel = "010") then                    -- A and B
    -- ------------------------------------------------------------
      Result  <= A and B;
      -- N
      NZVC(3) <= A(7) and B(7);
      -- Z
      if ((A and B) = x"00") then
        NZVC(2) <= '1';
      else
        NZVC(2) <= '0';
      end if;
      -- V y C no aplican
      NZVC(1) <= '0';
      NZVC(0) <= '0';

    -- ------------------------------------------------------------
    elsif (ALU_Sel = "011") then                    -- A or B
    -- ------------------------------------------------------------
      Result  <= A or B;
      -- N
      NZVC(3) <= A(7) or B(7);
      -- Z
      if ((A or B) = x"00") then
        NZVC(2) <= '1';
      else
        NZVC(2) <= '0';
      end if;
      -- V y C no aplican
      NZVC(1) <= '0';
      NZVC(0) <= '0';

    -- ------------------------------------------------------------
    elsif (ALU_Sel = "100") then                    -- A + 1
    -- ------------------------------------------------------------
      Sum_uns := unsigned('0' & A) + 1;
      Result  <= std_logic_vector(Sum_uns(7 downto 0));
      -- N
      NZVC(3) <= Sum_uns(7);
      -- Z
      if (Sum_uns(7 downto 0) = x"00") then
        NZVC(2) <= '1';
      else
        NZVC(2) <= '0';
      end if;
      -- V: solo al pasar de x"7F" (+127) a x"80" (-128)
      if (A(7) = '0' and Sum_uns(7) = '1') then
        NZVC(1) <= '1';
      else
        NZVC(1) <= '0';
      end if;
      -- C: acarreo (al pasar de x"FF" a x"00")
      NZVC(0) <= Sum_uns(8);

    -- ------------------------------------------------------------
    elsif (ALU_Sel = "101") then                    -- A - 1
    -- ------------------------------------------------------------
      Sum_uns := unsigned('0' & A) - 1;
      Result  <= std_logic_vector(Sum_uns(7 downto 0));
      -- N
      NZVC(3) <= Sum_uns(7);
      -- Z
      if (Sum_uns(7 downto 0) = x"00") then
        NZVC(2) <= '1';
      else
        NZVC(2) <= '0';
      end if;
      -- V: solo al pasar de x"80" (-128) a x"7F" (+127)
      if (A(7) = '1' and Sum_uns(7) = '0') then
        NZVC(1) <= '1';
      else
        NZVC(1) <= '0';
      end if;
      -- C: prestamo (al pasar de x"00" a x"FF")
      NZVC(0) <= Sum_uns(8);

    -- ------------------------------------------------------------
    else                                            -- 110 y 111
    -- ------------------------------------------------------------
      Result <= x"00";
      NZVC   <= "0000";

    end if;

  end process;

end architecture;