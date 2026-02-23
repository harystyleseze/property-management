// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/access/AccessControl.sol";
import "@openzeppelin/contracts/utils/ReentrancyGuard.sol";

contract PropertyManagement is AccessControl, ReentrancyGuard {

    bytes32 public constant AGENT_ROLE = keccak256("AGENT_ROLE");

    IERC20 public immutable paymentToken;

    struct Property {
        uint256 id;
        string name;
        string description;
        uint256 price;
        bool isPurchased;
        address buyer;
        address agent;
        bool exists;
    }

    uint256 private nextPropertyId;
    mapping(uint256 => Property) private properties;
    uint256[] private propertyIds;

    event PropertyCreated(
        uint256 indexed id,
        address indexed agent,
        uint256 price
    );

    event PropertyRemoved(uint256 indexed id);

    event PropertyPurchased(
        uint256 indexed id,
        address indexed buyer
    );

    constructor(address _tokenAddress) {
        require(_tokenAddress != address(0), "Invalid token address");

        paymentToken = IERC20(_tokenAddress);

        // Grant admin role to deployer
        _grantRole(DEFAULT_ADMIN_ROLE, msg.sender);
    }

    function createProperty(
        string calldata _name,
        string calldata _description,
        uint256 _price
    ) external onlyRole(AGENT_ROLE) {

        require(bytes(_name).length > 0, "Name required");
        require(_price > 0, "Price must be greater than 0");

        nextPropertyId++;

        properties[nextPropertyId] = Property({
            id: nextPropertyId,
            name: _name,
            description: _description,
            price: _price,
            isPurchased: false,
            buyer: address(0),
            agent: msg.sender,
            exists: true
        });

        propertyIds.push(nextPropertyId);

        emit PropertyCreated(nextPropertyId, msg.sender, _price);
    }

    function removeProperty(uint256 _id)
        external
        onlyRole(DEFAULT_ADMIN_ROLE)
    {
        Property storage property = properties[_id];

        require(property.exists, "Property does not exist");
        require(!property.isPurchased, "Already sold");

        delete properties[_id];

        // Remove from propertyIds array
        for (uint256 i = 0; i < propertyIds.length; i++) {
            if (propertyIds[i] == _id) {
                propertyIds[i] = propertyIds[propertyIds.length - 1];
                propertyIds.pop();
                break;
            }
        }

        emit PropertyRemoved(_id);
    }

    function getProperty(uint256 _id)
        external
        view
        returns (Property memory)
    {
        require(properties[_id].exists, "Property not found");
        return properties[_id];
    }

    function getAllProperties()
        external
        view
        returns (Property[] memory)
    {
        Property[] memory result = new Property[](propertyIds.length);

        for (uint256 i = 0; i < propertyIds.length; i++) {
            result[i] = properties[propertyIds[i]];
        }

        return result;
    }

    function purchaseProperty(uint256 _id)
        external
        nonReentrant
    {
        Property storage property = properties[_id];

        require(property.exists, "Property does not exist");
        require(!property.isPurchased, "Property already sold");
        require(msg.sender != property.agent, "Agent cannot buy own property");

        uint256 price = property.price;

        property.isPurchased = true;
        property.buyer = msg.sender;

        bool success = paymentToken.transferFrom(
            msg.sender,
            property.agent,
            price
        );

        require(success, "Payment failed");

        emit PropertyPurchased(_id, msg.sender);
    }

    function totalProperties() external view returns (uint256) {
        return propertyIds.length;
    }
}