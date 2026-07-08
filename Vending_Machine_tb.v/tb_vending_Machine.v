module test_vending_machine;

    // Testbench signals
    reg clk;
    reg reset;
    reg [7:0] insert_cash;
    reg [7:0] item_price;
    reg item_available;
    reg select_item;
    reg cancel;

    wire [7:0] dispensed_item;
    wire [7:0] dispensed_change;
    wire error;

    // Instantiate the vending machine module
    vending_machine_mealy vm (
        .clk(clk),
        .reset(reset),
        .insert_cash(insert_cash),
        .item_price(item_price),
        .item_available(item_available),
        .select_item(select_item),
        .cancel(cancel),
        .dispensed_item(dispensed_item),
        .dispensed_change(dispensed_change),
        .error(error)
    );

    // Clock generation
    always begin
        #5 clk = ~clk;
    end

    // Initial block to run the test cases
    initial begin

        // Initialize signals
        clk = 0;
        reset = 0;
        insert_cash = 0;
        item_price = 0;
        item_available = 0;
        select_item = 0;
        cancel = 0;

        // Reset the machine
        #10 reset = 1;
        #10 reset = 0;

    // Test Case 1: Insert cash and select item
#10 insert_cash = 40;     // Insert 40 units of cash
#10 select_item = 1;      // Item is selected
item_available = 1;       // Item is available
item_price = 30;          // Item price is 30

#30;

// Check that item is dispensed and no error
if (dispensed_item != 8'b1 || error != 0)
    $display("Test Case 1 Failed");
else
    $display("Test Case 1 Passed");


// Reset the machine
#10 reset = 1;
#10 reset = 0;


// Test Case 2: Insufficient cash
insert_cash = 25;         // Insert 25 units of cash
#10 select_item = 1;      // Item is selected
item_price = 40;          // Item price is 40
item_available = 1;       // Item is available

#30;

// Check for error due to insufficient cash
if (error != 1)
    $display("Test Case 2 Failed");
else
    $display("Test Case 2 Passed");


// Reset the machine
#10 reset = 1;
#10 reset = 0;


// Test Case 3: Cancel the transaction
insert_cash = 40;         // Insert 40 units of cash
#10 cancel = 1;           // Transaction is canceled

#30;

// Check that cash is returned
if (dispensed_change != 40)
    $display("Test Case 3 Failed");
else
    $display("Test Case 3 Passed");


// Reset the machine
#10 reset = 1;
#10 reset = 0;

cancel = 0;

        // Test Case 4: Item unavailable
        insert_cash = 50;      // Insert 50 units of cash
        #10 select_item = 1;   // Item is selected
        item_price = 30;       // Item price is 30
        item_available = 0;    // Item is unavailable

        #30;

        // Check for error due to unavailable item
        if (error != 1)
            $display("Test Case 4 Failed");
        else
            $display("Test Case 4 Passed");

        $finish;

    end
endmodule