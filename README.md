# Requirement for the Task

- create a property.
- add intuitive property details during creation.
- remove a property.
- get all properties.
- properties are for sale and have their prices.
- buy / purchase property.
- use the openzeppellin library for payments with your own token.
- Introduce the use of role based access with modifiers.


## Steps

### Preliminary

On ERC20 Token - PMT
token.mint(deployer, 1_000_000 ether);

mint to buyer

token.mint(buyerAddress, 1000 ether);

Buyer can then call purchase

marketplace.purchaseProperty(propertyId);

Deploy the PM Contract

1. Admin calls:

grantRole(AGENT_ROLE, agentAddress);
or use keccak256("AGENT_ROLE") for role

2. Create Property

Agent calls:

createProperty("Villa", "Luxury 5 bedroom", 1000 ether);

3. Buyer Approves Token

Buyer must call on ERC20 contract:

approve(marketplaceAddress, price);

4. Buyer Purchases

Buyer calls:

purchaseProperty(propertyId);
