// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract HotelRoom {

    enum Statuses { Vacant, Occupied }
    Statuses public currentStatus;

    event Occupy(address indexed _occupant, uint256 _amount);
    event Checkout(address indexed _occupant);

  
    address payable public owner;

    address public occupant;


    constructor() {
        owner = payable(msg.sender);
        currentStatus = Statuses.Vacant;
    }

    modifier onlyWhileVacant() {
        require(currentStatus == Statuses.Vacant, "Currently occupied.");
        _;
    }

    modifier costs(uint256 _amount) {
        require(msg.value >= _amount, "Not enough Ether provided.");
        _;
    }


    function book() public payable onlyWhileVacant costs(2 ether) {
        currentStatus = Statuses.Occupied;
        occupant = msg.sender;

    
        (bool sent, ) = owner.call{value: msg.value}("");
        require(sent, "Payment transfer failed");

        emit Occupy(msg.sender, msg.value);
    }

  
    function checkout() public {
        require(currentStatus == Statuses.Occupied, "Room is already vacant.");
        require(msg.sender == occupant, "Only occupant can checkout.");

        currentStatus = Statuses.Vacant;
        emit Checkout(msg.sender);

   
        occupant = address(0);
    }

  
    function getRoomStatus() public view returns (Statuses) {
        return currentStatus;
    }
}
