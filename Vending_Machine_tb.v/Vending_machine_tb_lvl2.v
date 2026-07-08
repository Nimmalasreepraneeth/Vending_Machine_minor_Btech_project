module vending_machine_level2_tb;

//=====================================================
// INPUTS
//=====================================================

reg clk;
reg reset;

reg coin_5;
reg coin_10;
reg coin_20;

reg [2:0] select_item;
reg select;

reg cancel;

//=====================================================
// OUTPUTS
//=====================================================

wire dispense;
wire [2:0] dispensed_item;
wire [7:0] dispensed_change;
wire error;
wire out_of_stock;

//=====================================================
// DUT INSTANTIATION
//=====================================================

vending_machine_level2 vm (

    .clk(clk),
    .reset(reset),

    .coin_5(coin_5),
    .coin_10(coin_10),
    .coin_20(coin_20),

    .select_item(select_item),
    .select(select),

    .cancel(cancel),

    .dispense(dispense),
    .dispensed_item(dispensed_item),
    .dispensed_change(dispensed_change),

    .error(error),
    .out_of_stock(out_of_stock)

);

//=====================================================
// CLOCK GENERATION
//=====================================================

always #5 clk = ~clk;

//=====================================================
// INITIAL BLOCK
//=====================================================

initial begin

    //=================================================
    // INITIALIZATION
    //=================================================

    clk = 0;
    reset = 0;

    coin_5 = 0;
    coin_10 = 0;
    coin_20 = 0;

    select_item = 0;
    select = 0;

    cancel = 0;

    //=================================================
    // RESET MACHINE
    //=================================================

    #10 reset = 1;
    #10 reset = 0;

    //=================================================
    // TEST CASE 1
    // Exact Balance Purchase
    // Dairy Milk = 20
    //=================================================

    $display("\n========== TEST CASE 1 ==========");

    #10 coin_20 = 1;
    #10 coin_20 = 0;

    #10 select_item = 3'b000;
        select = 1;

    #10 select = 0;

    #50;

    //=================================================
    // TEST CASE 2
    // Excess Balance With Change Return
    // Chikki = 15
    //=================================================

    $display("\n========== TEST CASE 2 ==========");

    #10 coin_20 = 1;
    #10 coin_20 = 0;

    #10 select_item = 3'b011;
        select = 1;

    #10 select = 0;

    #50;

    //=================================================
    // TEST CASE 3
    // Insufficient Balance
    // Crispello = 25
    //=================================================

    $display("\n========== TEST CASE 3 ==========");

    #10 coin_10 = 1;
    #10 coin_10 = 0;

    #10 select_item = 3'b001;
        select = 1;

    #10 select = 0;

    // Insert More Money

    #30 coin_20 = 1;
    #10 coin_20 = 0;

    #20 select = 1;
    #10 select = 0;

    #50;

    //=================================================
    // TEST CASE 4
    // User Cancel Transaction
    //=================================================

    $display("\n========== TEST CASE 4 ==========");

    #10 coin_20 = 1;
    #10 coin_20 = 0;

    #20 cancel = 1;
    #10 cancel = 0;

    #50;

    //=================================================
    // TEST CASE 5
    // Timeout Case
    //=================================================

    $display("\n========== TEST CASE 5 ==========");

    #10 coin_10 = 1;
    #10 coin_10 = 0;

    // Wait Long Enough For Timeout

    #150;

    //=================================================
    // TEST CASE 6
    // Out Of Stock Condition
    // Polo Stock Exhaustion
    //=================================================

    $display("\n========== TEST CASE 6 ==========");

    // Purchase Polo 10 Times

    repeat(10) begin

        #10 coin_10 = 1;
        #10 coin_10 = 0;

        #10 select_item = 3'b010;
            select = 1;

        #10 select = 0;

        #40;

    end

    // Attempt 11th Purchase

    #10 coin_10 = 1;
    #10 coin_10 = 0;

    #10 select_item = 3'b010;
        select = 1;

    #10 select = 0;

    #50;

    //=================================================
    // TEST CASE 7
    // Multiple Coin Accumulation
    // Crispello = 25
    //=================================================

    $display("\n========== TEST CASE 7 ==========");

    #10 coin_5 = 1;
    #10 coin_5 = 0;

    #10 coin_20 = 1;
    #10 coin_20 = 0;

    #10 select_item = 3'b001;
        select = 1;

    #10 select = 0;

    #50;

    //=================================================
    // TEST CASE 8
    // Tea Powder 5 Purchase
    //=================================================

    $display("\n========== TEST CASE 8 ==========");

    #10 coin_5 = 1;
    #10 coin_5 = 0;

    #10 select_item = 3'b100;
        select = 1;

    #10 select = 0;

    #50;

    //=================================================
    // TEST CASE 9
    // Tea Powder 10 Purchase
    //=================================================

    $display("\n========== TEST CASE 9 ==========");

    #10 coin_10 = 1;
    #10 coin_10 = 0;

    #10 select_item = 3'b101;
        select = 1;

    #10 select = 0;

    #50;

    //=================================================
    // TEST CASE 10
    // Consecutive Transactions
    //=================================================

    $display("\n========== TEST CASE 10 ==========");

    // Transaction 1

    #10 coin_20 = 1;
    #10 coin_20 = 0;

    #10 select_item = 3'b000;
        select = 1;

    #10 select = 0;

    #40;

    // Transaction 2

    #10 coin_20 = 1;
    #10 coin_20 = 0;

    #10 select_item = 3'b011;
        select = 1;

    #10 select = 0;

    #50;

    //=================================================
    // END SIMULATION
    //=================================================

    $display("\n========== ALL TEST CASES COMPLETED ==========");

    #50;

    $finish;

end

endmodule
