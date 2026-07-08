module vending_machine_level2(

    input clk,
    input reset,

    // Coin Inputs
    input coin_5,
    input coin_10,
    input coin_20,

    // Item Selection
    input [2:0] select_item,
    input select,

    // Cancel Transaction
    input cancel,

    // Outputs
    output reg dispense,
    output reg [2:0] dispensed_item,
    output reg [7:0] dispensed_change,
    output reg error,
    output reg out_of_stock

);

//=====================================================
// STATE DECLARATION
//=====================================================

reg [2:0] current_state, next_state;

parameter IDLE            = 3'b000,
          COLLECT_MONEY   = 3'b001,
          CHECK_ITEM      = 3'b010,
          DISPENSE_ITEM   = 3'b011,
          RETURN_CHANGE   = 3'b100,
          CANCEL_STATE    = 3'b101,
          ERROR_STATE     = 3'b110,
          TIMEOUT_STATE   = 3'b111;

//=====================================================
// INTERNAL REGISTERS
//=====================================================

// Balance Register
reg [7:0] balance;

// Timeout Counter
reg [3:0] timeout_counter;

parameter TIMEOUT_LIMIT = 5;

// Product Prices
reg [7:0] price [0:5];

// Product Stocks
reg [3:0] stock [0:5];

//=====================================================
// INITIALIZATION
//=====================================================

integer i;

initial begin

    // Product Prices

    price[0] = 20; // Dairy Milk
    price[1] = 25; // Crispello
    price[2] = 10; // Polo
    price[3] = 15; // Chikki
    price[4] = 5;  // Tea Powder 5
    price[5] = 10; // Tea Powder 10

    // Initial Stock = 10

    for(i = 0; i < 6; i = i + 1)
        stock[i] = 10;

end

//=====================================================
// SEQUENTIAL BLOCK
//=====================================================

always @(posedge clk or posedge reset) begin

    if(reset) begin

        current_state <= IDLE;

        balance <= 0;

        dispense <= 0;

        dispensed_item <= 0;
        dispensed_change <= 0;

        error <= 0;
        out_of_stock <= 0;

        timeout_counter <= 0;

    end

    else begin

        current_state <= next_state;

        case(current_state)

        //=================================================
        // IDLE STATE
        //=================================================

        IDLE: begin

            dispense <= 0;

            error <= 0;
            out_of_stock <= 0;

            dispensed_item <= 0;
            dispensed_change <= 0;

            timeout_counter <= 0;

            if(coin_5) begin

                balance <= balance + 5;

                $display("5 Rupees Inserted");
                $display("Current Balance = %0d", balance + 5);

            end

            else if(coin_10) begin

                balance <= balance + 10;

                $display("10 Rupees Inserted");
                $display("Current Balance = %0d", balance + 10);

            end

            else if(coin_20) begin

                balance <= balance + 20;

                $display("20 Rupees Inserted");
                $display("Current Balance = %0d", balance + 20);

            end

        end

        //=================================================
        // COLLECT MONEY STATE
        //=================================================

        COLLECT_MONEY: begin

            // Additional Coin Collection

            if(coin_5) begin

                balance <= balance + 5;

                timeout_counter <= 0;

                $display("5 Rupees Inserted");
                $display("Current Balance = %0d", balance + 5);

            end

            else if(coin_10) begin

                balance <= balance + 10;

                timeout_counter <= 0;

                $display("10 Rupees Inserted");
                $display("Current Balance = %0d", balance + 10);

            end

            else if(coin_20) begin

                balance <= balance + 20;

                timeout_counter <= 0;

                $display("20 Rupees Inserted");
                $display("Current Balance = %0d", balance + 20);

            end

            else begin

                timeout_counter <= timeout_counter + 1;

                $display("Waiting For User Selection...");
                $display("Timeout Counter = %0d", timeout_counter);

            end

        end

        //=================================================
        // CHECK ITEM STATE
        //=================================================

        CHECK_ITEM: begin

            $display("=================================");
            $display("Checking Selected Item");
            $display("=================================");

            // Out Of Stock

            if(stock[select_item] == 0) begin

                out_of_stock <= 1;

                $display("Selected Item Out Of Stock");

            end

            // Sufficient Balance

            else if(balance >= price[select_item]) begin

                $display("Sufficient Balance Available");
                $display("Selected Item Price = %0d",
                          price[select_item]);

            end

            // Insufficient Balance

            else begin

                error <= 1;

                $display("ERROR : Insufficient Balance");
                $display("Inserted Balance = %0d", balance);
                $display("Required Amount = %0d",price[select_item]);

                $display("Please Insert More Coins");

            end

            $display("=================================");

        end

        //=================================================
        // DISPENSE ITEM STATE
        //=================================================

        DISPENSE_ITEM: begin

            dispense <= 1;

            dispensed_item <= select_item;

            balance <= balance - price[select_item];

            stock[select_item] <= stock[select_item] - 1;

            $display("=================================");
            $display("Dispensing Item");

            case(select_item)

                3'b000:
                    $display("Item : Dairy Milk");

                3'b001:
                    $display("Item : Crispello");

                3'b010:
                    $display("Item : Polo");

                3'b011:
                    $display("Item : Chikki");

                3'b100:
                    $display("Item : Tea Powder 5");

                3'b101:
                    $display("Item : Tea Powder 10");

            endcase

            $display("Remaining Stock = %0d",
                      stock[select_item] - 1);

            $display("=================================");

        end

        //=================================================
        // RETURN CHANGE STATE
        //=================================================

        RETURN_CHANGE: begin

            dispensed_change <= balance;

            $display("=================================");
            $display("Please Collect Change");
            $display("Returned Amount = %0d", balance);
            $display("=================================");

            balance <= 0;

        end

        //=================================================
        // CANCEL STATE
        //=================================================

        CANCEL_STATE: begin

            dispensed_change <= balance;

            $display("=================================");
            $display("Transaction Cancelled By User");
            $display("Returning Amount = %0d", balance);
            $display("Please Collect Cash");
            $display("=================================");

            balance <= 0;

        end

        //=================================================
        // ERROR STATE
        //=================================================

        ERROR_STATE: begin

            error <= 1;

            $display("=================================");

            // Item Unavailable

            if(stock[select_item] == 0) begin

                $display("ERROR : Selected Item Out Of Stock");

                $display("Returning Amount = %0d", balance);

                dispensed_change <= balance;

                balance <= 0;

            end

            // Insufficient Balance

            else if(balance < price[select_item]) begin

                $display("ERROR : Insufficient Balance");

                $display("Inserted Balance = %0d", balance);

                $display("Required Amount = %0d",price[select_item]);

                $display("Please Insert More Coins");

            end

            // Invalid Case

            else begin

                $display("ERROR : Invalid Transaction");

            end

            $display("=================================");

        end

        //=================================================
        // TIMEOUT STATE
        //=================================================

        TIMEOUT_STATE: begin

            dispensed_change <= balance;

            $display("=================================");
            $display("Transaction Timeout");
            $display("No Activity Detected");
            $display("Returning Amount = %0d", balance);
            $display("Please Collect Cash");
            $display("=================================");

            balance <= 0;

        end

        endcase

    end

end

//=====================================================
// NEXT STATE LOGIC
//=====================================================

always @(*) begin

    next_state = current_state;

    case(current_state)

    //=================================================
    // IDLE STATE
    //=================================================

    IDLE: begin

        if(coin_5 || coin_10 || coin_20)
            next_state = COLLECT_MONEY;

        else
            next_state = IDLE;

    end

    //=================================================
    // COLLECT MONEY STATE
    //=================================================

    COLLECT_MONEY: begin

        if(cancel)
            next_state = CANCEL_STATE;

        else if(timeout_counter >= TIMEOUT_LIMIT)
            next_state = TIMEOUT_STATE;

        else if(select)
            next_state = CHECK_ITEM;

        else
            next_state = COLLECT_MONEY;

    end

    //=================================================
    // CHECK ITEM STATE
    //=================================================

    CHECK_ITEM: begin

        // Out Of Stock

        if(stock[select_item] == 0)
            next_state = ERROR_STATE;

        // Sufficient Balance

        else if(balance >= price[select_item])
            next_state = DISPENSE_ITEM;

        // Insufficient Balance

        else
            next_state = ERROR_STATE;

    end

    //=================================================
    // DISPENSE ITEM STATE
    //=================================================

    DISPENSE_ITEM: begin

        if(balance > price[select_item])
            next_state = RETURN_CHANGE;

        else
            next_state = IDLE;

    end

    //=================================================
    // RETURN CHANGE STATE
    //=================================================

    RETURN_CHANGE:
        next_state = IDLE;

    //=================================================
    // CANCEL STATE
    //=================================================

    CANCEL_STATE:
        next_state = IDLE;

    //=================================================
    // ERROR STATE
    //=================================================

    ERROR_STATE: begin

        // Out Of Stock → Return Money

        if(stock[select_item] == 0)
            next_state = RETURN_CHANGE;

        // Insufficient Balance → Wait Again

        else if(balance < price[select_item])
            next_state = COLLECT_MONEY;

        else
            next_state = IDLE;

    end

    //=================================================
    // TIMEOUT STATE
    //=================================================

    TIMEOUT_STATE:
        next_state = RETURN_CHANGE;

    default:
        next_state = IDLE;

    endcase

end

endmodule