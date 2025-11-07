// SPDX-License-Identifier: MIT
pragma solidity ^0.8.2;

enum Status {
    Success,
    Failure
}
contract SpilltotalBill {
    address payable owner;
    bool public addressSet;
    uint256 public totalBill;
    uint256 public  billPerUser;
    uint256 public  totalCollected;
    mapping(address => uint) public userWiseSplit;
    event totalBillPaid(address indexed payer, uint256 amount, Status status);
    event totalBillAssigned(address indexed payer, uint256 amount);
    uint256 public totalUsers;
    modifier onlyOwner() {
        require(msg.sender == owner, "Only accessable for Owner");
        _;
    }
    constructor(uint256 _totalBill, uint256 _totalUsers) {
        totalBill = _totalBill;
        totalUsers = _totalUsers;
        owner = payable(msg.sender);
        billPerUser = totalBill / totalUsers;
        addressSet=false;
    }

    function setAddresses(
        address[] memory _userAddresses
    ) public onlyOwner returns (Status) {
        require(addressSet==false,"Addresses already setted");
        require(
            _userAddresses.length == totalUsers,
            "Please provide the correct number of users"
        );
        for (uint256 i = 0; i < totalUsers; i++) {
            require(_userAddresses[i] != address(0), "Invalid address");
            require(userWiseSplit[_userAddresses[i]] == 0, "Duplicate address");
            userWiseSplit[_userAddresses[i]] = billPerUser;
            emit totalBillAssigned(_userAddresses[i], billPerUser);
        }
        addressSet=true;
        return Status.Success;
    }
    function paytotalBill() public payable returns (Status) {
        require(userWiseSplit[msg.sender] > 0, "You are not in the list");
        require(
            msg.value == userWiseSplit[msg.sender],
            "Please pay the totalBill"
        );
        userWiseSplit[msg.sender] = 0;
        totalCollected += msg.value;
        emit totalBillPaid(msg.sender, msg.value, Status.Success);
        return Status.Success;
    }
    function withdraw() public returns (bool) {
        uint amount = address(this).balance;
        require(
            amount > 0 && totalCollected == totalBill,
            "Nothing to withdraw"
        );
        (bool success, ) = owner.call{value: amount}("");
        require(success, "Failure");
        return success;
    }
    function getBillStatus()
        public
        view
        returns (
            uint256 total,
            uint256 perPerson,
            uint256 collected,
            uint256 remaining
        )
    {
        return (
            totalBill,
            billPerUser,
            totalCollected,
            totalBill - totalCollected
        );
    }
}
