const { ethers } = require("hardhat");
const fs = require("fs");

async function main() {

    const RiskEngine = await ethers.getContractFactory("RiskEngine");
    const riskEngine = await RiskEngine.deploy();

    await riskEngine.waitForDeployment();

     console.log("RiskEngine deployed: ", await riskEngine.getAddress());

     const signers = await ethers.getSigners();

     const users = signers.slice(1, 21); //20 Users Simulated
     const steps = 200;

     let result = [];

     result.push("step,prime,stable,speculative,toxic");

     console.log("USers Simulated: ", users.length);

     //Simulated 50 Transitions
     for(let step = 0; step < steps; step++) {

        for(let user of users ) {

           const random = Math.floor(Math.random() * 10000);
           await riskEngine.updateRISK(user.address,random);
        
     }

     let prime = 0;
     let stable = 0;
     let speculative = 0;
     let toxic = 0;

      for (let user of users ) {

        const risk = await riskEngine.getRiskScore(user.address);

        if(risk == 0) prime++;
        if(risk == 1) stable++;
        if(risk == 2) speculative++;
        if(risk == 3) toxic++;

      }

      result.push(`${step},${prime},${stable},${speculative},${toxic}`);
    }
    fs.writeFileSync("risk-results.csv",result.join("\n"));
      console.log("File created: risk_result.csv" )
}

main().catch((error) => {
    console.error(error);
    process.exitCode = 1;
});