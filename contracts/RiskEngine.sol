// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract RiskEngine {
    
    
    enum RiskLevel {
        Prime,
        Stable,
        Speculative,
        Toxic
    }

    address public owner;

    mapping(address => RiskLevel) public userRisk;

    //TransitionMatrix[from][to] = probability in basis points(10000 = 100%)
    mapping(uint => mapping(uint => uint)) public transitionMatrix;

    event RiskUpdate(address indexed user, RiskLevel newRisk);
    
    modifier onlyOwner() {
        require(msg.sender == owner, "You dont have permision!");
        _;
    }

    constructor() {
        owner = msg.sender;

    

    //Default Matrix Example
    _setRow(0, [8500, 1200, 250, 50]);
    _setRow(1, [2000, 6000, 1500, 500]);
    _setRow(2, [500, 2000, 5000, 2500]);
    _setRow(3, [100, 400, 2000, 7500]);
    
    }

    //FUNCTION SET ROW
    function _setRow(uint from, uint16[4] memory probs) internal {
        uint sum;
        for (uint i = 0; i < 4; i++) {
            transitionMatrix[from][i] = probs[i];
            sum += probs[i];
        }
        require(sum == 10000,"Inavalid Probabilities");
    }

    //FUNCTION TRANSITION ROW
    function setTransitionRow(uint from, uint16[4] memory probs) external onlyOwner {
         
         _setRow(from, probs);
        
    }

    //FUNCTION UPDATE RISK
    function updateRISK(address user, uint random) external onlyOwner {

        RiskLevel current = userRisk[user];
        uint r = random % 10000;
        uint cumulative;

        for (uint i = 0; i < 4; i++){
             
             cumulative += transitionMatrix[uint(current)][i];

             if (r < cumulative) {
                userRisk[user] = RiskLevel(i);
                emit RiskUpdate(user, RiskLevel(i));
                break;
             }

        }
    }

    //FUNCTION GET RISK SCORE
    function getRiskScore(address user) external view returns (uint) {
        return uint(userRisk[user]); 
    } 

}