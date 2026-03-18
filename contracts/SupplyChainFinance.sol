// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

contract SupplyChainFinance {
    address public buyer;
    address public supplier;

    uint public totalQuantity;
    uint public pricePerUnit;
    uint public deliveredQuantity;
    uint public totalPaid;

    bool public orderCreated;

    constructor(address _supplier) {
        buyer = msg.sender;
        supplier = _supplier;
    }

    // Step 1: Buyer creates order and deposits full payment
    function createOrder(
        uint _totalQuantity,
        uint _pricePerUnit
    ) public payable {
        require(msg.sender == buyer, "Only buyer can create order");
        require(!orderCreated, "Order already created");

        uint totalCost = _totalQuantity * _pricePerUnit;
        require(msg.value == totalCost, "Incorrect payment amount");

        totalQuantity = _totalQuantity;
        pricePerUnit = _pricePerUnit;
        orderCreated = true;
    }

    // Step 2: Supplier confirms partial delivery
    function confirmDelivery(uint _quantity) public {
        require(msg.sender == supplier, "Only supplier can confirm delivery");
        require(orderCreated, "Order not created yet");
        require(
            deliveredQuantity + _quantity <= totalQuantity,
            "Exceeds total quantity"
        );

        uint payment = _quantity * pricePerUnit;
        deliveredQuantity += _quantity;
        totalPaid += payment;

        (bool success, ) = payable(supplier).call{value: payment}("");
        require(success, "Payment failed");
    }

    // View remaining quantity
    function remainingQuantity() public view returns (uint) {
        return totalQuantity - deliveredQuantity;
    }

    // View contract balance
    function contractBalance() public view returns (uint) {
        return address(this).balance;
    }
}
