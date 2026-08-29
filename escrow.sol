// SPDX-License-Identifier: LGPL-3.0-only

pragma solidity 0.8.24;

/// @title Escrow
/// @notice Trustless ETH escrow between a buyer and a seller.
/// @dev Hardened version: safe ETH transfer via `call`, custom errors,
///      zero-address checks, and events for on-chain indexing.
contract Escrow {

    address public immutable buyer;
    address public immutable seller;
    uint256 public amount;
    bool public completed;

    error ZeroAddress();
    error NotBuyer();
    error AlreadyCompleted();
    error NotFunded();
    error AlreadyFunded();
    error NoValueSent();
    error TransferFailed();

    event Deposited(address indexed buyer, uint256 amount);
    event DeliveryConfirmed(address indexed seller, uint256 amount);
    event Cancelled(address indexed buyer, uint256 amount);

    constructor(address buyer_, address seller_) {
        if (buyer_ == address(0) || seller_ == address(0)) revert ZeroAddress();
        buyer = buyer_;
        seller = seller_;
    }

    modifier onlyBuyer() {
        if (msg.sender != buyer) revert NotBuyer();
        _;
    }

    modifier notCompleted() {
        if (completed) revert AlreadyCompleted();
        _;
    }

    modifier isFunded() {
        if (amount == 0) revert NotFunded();
        _;
    }

    function deposit() public payable onlyBuyer notCompleted {
        if (amount != 0) revert AlreadyFunded();
        if (msg.value == 0) revert NoValueSent();

        amount = msg.value;

        emit Deposited(msg.sender, msg.value);
    }

    function confirmDelivery() public onlyBuyer notCompleted isFunded {
        completed = true;
        uint256 payoutAmount = amount;

        (bool success, ) = payable(seller).call{value: payoutAmount}("");
        if (!success) revert TransferFailed();

        emit DeliveryConfirmed(seller, payoutAmount);
    }

    function cancel() public onlyBuyer notCompleted isFunded {
        completed = true;
        uint256 refundAmount = amount;

        (bool success, ) = payable(buyer).call{value: refundAmount}("");
        if (!success) revert TransferFailed();

        emit Cancelled(buyer, refundAmount);
    }
}
