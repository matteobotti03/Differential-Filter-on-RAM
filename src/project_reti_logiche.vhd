library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
entity project_reti_logiche is
    port (
        i_clk : in std_logic;
        i_rst : in std_logic;
        i_start : in std_logic;
        i_add : in std_logic_vector(15 downto 0);
        o_done : out std_logic;
        o_mem_addr : out std_logic_vector(15 downto 0);
        i_mem_data : in std_logic_vector(7 downto 0);
        o_mem_data : out std_logic_vector(7 downto 0);
        o_mem_we : out std_logic;
        o_mem_en : out std_logic
        );
end project_reti_logiche;
architecture Behavioral of project_reti_logiche is
    type STATE_TYPE is (
        IDLE,
        IDLE_1,
        READ_K1,
        READ_K2,
        READ_S,
        SET_C1_F3,
        SET_C2_F3,
        SET_C3_F3,
        SET_C4_F3,
        SET_C5_F3,
        SET_C6_F3,
        SET_C7_F3,
        SET_C1_F5,
        SET_C2_F5,
        SET_C3_F5,
        SET_C4_F5,
        SET_C5_F5,
        SET_C6_F5,
        SET_C7_F5,
        SET_POINTERS,
        PRE_GET_DATA,
        GET_DATA,
        CALC_SUM,
        CALC_NORM,
        NORM,
        SATURATE,
        PREPARE_STORE,
        STORE_RESULT,
        POST_STORE,
        FINISH
        );
    type coeff_array is array (0 to 6) of signed(7 downto 0);
    signal curr_state : STATE_TYPE;
    signal next_state : STATE_TYPE;
    signal filter : coeff_array;
    signal curr_seq : coeff_array;
    signal mem_ptr : unsigned(15 downto 0);
    signal out_ptr : unsigned(15 downto 0);
    signal k_sig : unsigned(15 downto 0);
    signal base_addr : unsigned(15 downto 0);
    signal sat_res : signed(7 downto 0);
    signal sum_res : signed(18 downto 0);
    signal norm_res : signed(18 downto 0);
    signal norm_tmp : signed(18 downto 0);
    signal in_idx : integer range 0 to 65535;
    signal out_idx : integer range 0 to 65535;
    signal center : integer := 3;
    signal counter : integer range 0 to 3;
    signal final_res : std_logic_vector (7 downto 0);
    signal s : std_logic;
    begin
    process(i_clk, i_rst)
        begin
        if i_rst = '1' then
            curr_state <= IDLE;
            mem_ptr <= (others => '0');
            out_ptr <= (others => '0');
            base_addr <= (others => '0');
            final_res <= (others => '0');
            sat_res <= (others => '0');
            sum_res <= (others => '0');
            norm_res <= (others => '0');
            norm_tmp <= (others => '0');
            k_sig <= (others => '0');
            s <= '0';
            in_idx <= 0;
            out_idx <= 0;
            counter <= 0;
            for i in 0 to 6 loop
                filter(i) <= (others => '0');
                curr_seq(i) <= (others => '0');
            end loop;
        elsif rising_edge(i_clk) then
            curr_state <= next_state;
            case curr_state is
                when IDLE =>
                mem_ptr <= unsigned(i_add);
                base_addr <= unsigned(i_add);
                final_res <= (others => '0');
                sat_res <= (others => '0');
                sum_res <= (others => '0');
                norm_res <= (others => '0');
                k_sig <= (others => '0');
                s <= '0';
                in_idx <= 0;
                out_idx <= 0;
                counter <= 3;
                for i in 0 to 6 loop
                    filter(i) <= (others => '0');
                    curr_seq(i) <= (others => '0');
                end loop;
                when IDLE_1 =>
                mem_ptr <= mem_ptr + 1;
                when READ_K1 =>
                k_sig(15 downto 8) <= unsigned(i_mem_data);
                mem_ptr <= mem_ptr + 1;
                when READ_K2 =>
                k_sig(7 downto 0) <= unsigned(i_mem_data);
                mem_ptr <= mem_ptr + 1;
                when READ_S =>
                s <= i_mem_data(0);
                mem_ptr <= mem_ptr + 1;
                when SET_C1_F3 =>
                if s = '0' then
                    filter(0) <= (others => '0');
                end if;
                mem_ptr <= mem_ptr + 1;
                when SET_C2_F3 =>
                if s = '0' then
                    filter(1) <= signed(i_mem_data);
                end if;
                mem_ptr <= mem_ptr + 1;
                when SET_C3_F3 =>
                if s = '0' then
                    filter(2) <= signed(i_mem_data);
                end if;
                mem_ptr <= mem_ptr + 1;
                when SET_C4_F3 =>
                if s = '0' then
                    filter(3) <= signed(i_mem_data);
                end if;
                mem_ptr <= mem_ptr + 1;
                when SET_C5_F3 =>
                if s = '0' then
                    filter(4) <= signed(i_mem_data);
                end if;
                mem_ptr <= mem_ptr + 1;
                when SET_C6_F3 =>
                if s = '0' then
                    filter(5) <= signed(i_mem_data);
                end if;
                mem_ptr <= mem_ptr + 1;
                when SET_C7_F3 =>
                if s = '0' then
                    filter(6) <= (others => '0');
                end if;
                mem_ptr <= mem_ptr + 1;
                when SET_C1_F5 =>
                if s = '1' then
                    filter(0) <= signed(i_mem_data);
                end if;
                mem_ptr <= mem_ptr + 1;
                when SET_C2_F5 =>
                if s = '1' then
                    filter(1) <= signed(i_mem_data);
                end if;
                mem_ptr <= mem_ptr + 1;
                when SET_C3_F5 =>
                if s = '1' then
                    filter(2) <= signed(i_mem_data);
                end if;
                mem_ptr <= mem_ptr + 1;
                when SET_C4_F5 =>
                if s = '1' then
                    filter(3) <= signed(i_mem_data);
                end if;
                mem_ptr <= mem_ptr + 1;
                when SET_C5_F5 =>
                if s = '1' then
                    filter(4) <= signed(i_mem_data);
                end if;
                mem_ptr <= mem_ptr + 1;
                when SET_C6_F5 =>
                if s = '1' then
                    filter(5) <= signed(i_mem_data);
                end if;
                mem_ptr <= mem_ptr + 1;
                when SET_C7_F5 =>
                if s = '1' then
                    filter(6) <= signed(i_mem_data);
                end if;
                when SET_POINTERS =>
                out_ptr <= base_addr + 17 + k_sig;
                when GET_DATA =>
                for i in 0 to 5 loop
                    curr_seq(i) <= curr_seq(i + 1);
                end loop;
                if in_idx < k_sig then
                    curr_seq(6) <= signed(i_mem_data);
                    mem_ptr <= mem_ptr + 1;
                    in_idx <= in_idx + 1;
                else
                    curr_seq(6) <= (others => '0');
                    counter <= counter - 1;
                end if;
                when CALC_SUM =>
                sum_res <= (
                resize((filter(0) * curr_seq(0)), 19) +
                resize((filter(1) * curr_seq(1)), 19) +
                resize((filter(2) * curr_seq(2)), 19) +
                resize((filter(3) * curr_seq(3)), 19) +
                resize((filter(4) * curr_seq(4)), 19) +
                resize((filter(5) * curr_seq(5)), 19) +
                resize((filter(6) * curr_seq(6)), 19)
                );
            when CALC_NORM =>
            if s = '0' then
                norm_tmp <= resize((shift_right(sum_res, 4) + shift_right(sum_res, 6) + shift_right(sum_res, 8) + shift_right(sum_res, 10)), 19);
            else
                norm_tmp <= resize((shift_right(sum_res, 6) + shift_right(sum_res, 10)), 19);
            end if;
            when NORM =>
            if s = '0' then
                if sum_res(18) = '1' then
                    norm_res <= norm_tmp + 4;
                else
                    norm_res <= norm_tmp;
                end if;
            else
                if sum_res(18) = '1' then
                    norm_res <= norm_tmp + 2;
                else
                    norm_res <= norm_tmp;
                end if;
            end if;
            when SATURATE =>
            if to_integer(norm_res) < -128 then
                sat_res <= to_signed(-128, 8);
            elsif to_integer(norm_res) > 127 then
                sat_res <= to_signed(127, 8);
            else
                sat_res <= resize(norm_res, 8);
            end if;
            when PREPARE_STORE =>
            final_res <= std_logic_vector(sat_res);
            when POST_STORE =>
            out_idx <= out_idx + 1;
            out_ptr <= out_ptr + 1;
            when others =>
            null;
        end case;
    end if;
end process;
process(curr_state, next_state, base_addr, k_sig, i_start, in_idx, out_idx, counter, norm_tmp, norm_res, sat_res, final_res, sum_res, out_ptr, mem_ptr, s, curr_seq, filter)
    begin
    next_state <= curr_state;
    o_mem_we <= '0';
    o_mem_en <= '0';
    o_done <= '0';
    o_mem_addr <= std_logic_vector(mem_ptr);
    o_mem_data <= (others => '0');
    case curr_state is
        when IDLE =>
        if i_start = '1' then
            next_state <= IDLE_1;
        end if;
        when IDLE_1 =>
        o_mem_en <= '1';
        next_state <= READ_K1;
        when READ_K1 =>
        o_mem_en <= '1';
        next_state <= READ_K2;
        when READ_K2 =>
        o_mem_en <= '1';
        next_state <= READ_S;
        when READ_S =>
        o_mem_en <= '1';
        next_state <= SET_C1_F3;
        when SET_C1_F3 =>
        o_mem_en <= '1';
        next_state <= SET_C2_F3;
        when SET_C2_F3 =>
        o_mem_en <= '1';
        next_state <= SET_C3_F3;
        when SET_C3_F3 =>
        o_mem_en <= '1';
        next_state <= SET_C4_F3;
        when SET_C4_F3 =>
        o_mem_en <= '1';
        next_state <= SET_C5_F3;
        when SET_C5_F3 =>
        o_mem_en <= '1';
        next_state <= SET_C6_F3;
        when SET_C6_F3 =>
        o_mem_en <= '1';
        next_state <= SET_C7_F3;
        when SET_C7_F3 =>
        o_mem_en <= '1';
        next_state <= SET_C1_F5;
        when SET_C1_F5 =>
        o_mem_en <= '1';
        next_state <= SET_C2_F5;
        when SET_C2_F5 =>
        o_mem_en <= '1';
        next_state <= SET_C3_F5;
        when SET_C3_F5 =>
        o_mem_en <= '1';
        next_state <= SET_C4_F5;
        when SET_C4_F5 =>
        o_mem_en <= '1';
        next_state <= SET_C5_F5;
        when SET_C5_F5 =>
        o_mem_en <= '1';
        next_state <= SET_C6_F5;
        when SET_C6_F5 =>
        o_mem_en <= '1';
        next_state <= SET_C7_F5;
        when SET_C7_F5 =>
        o_mem_en <= '1';
        next_state <= SET_POINTERS;
        when SET_POINTERS =>
        next_state <= PRE_GET_DATA;
        when PRE_GET_DATA =>
        o_mem_en <= '1';
        next_state <= GET_DATA;
        when GET_DATA =>
        o_mem_en <= '1';
        next_state <= CALC_SUM;
        when CALC_SUM =>
        if ((in_idx > center) or (in_idx = k_sig and counter > 0) or (in_idx = k_sig and counter = 0 and out_idx < k_sig - 1)) then
            next_state <= CALC_NORM;
        else
            if in_idx < k_sig then
                next_state <= PRE_GET_DATA;
            elsif counter > 0 then
                next_state <= GET_DATA;
            else
                next_state <= FINISH;
            end if;
        end if;
        when CALC_NORM =>
        next_state <= NORM;
        when NORM =>
        next_state <= SATURATE;
        when SATURATE =>
        next_state <= PREPARE_STORE;
        when PREPARE_STORE =>
        next_state <= STORE_RESULT;
        when STORE_RESULT =>
        o_mem_en <= '1';
        o_mem_we <= '1';
        o_mem_addr <= std_logic_vector(out_ptr);
        o_mem_data <= final_res;
        next_state <= POST_STORE;
        when POST_STORE =>
        if out_idx < k_sig - 1 then
            if in_idx < k_sig then
                next_state <= PRE_GET_DATA;
            elsif counter > 0 then
                next_state <= GET_DATA;
            else
                next_state <= CALC_SUM;
            end if;
        else
            next_state <= FINISH;
        end if;
        when FINISH =>
        o_done <= '1';
        if i_start = '0' then
            next_state <= IDLE;
        end if;
    end case;
end process;
end Behavioral;
