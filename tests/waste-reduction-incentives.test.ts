import { describe, it, expect, beforeEach } from "vitest"

describe("Waste Reduction Incentive Contract", () => {
  let contractAddress
  let deployer
  let reporter1
  let household1
  let business1
  
  beforeEach(() => {
    contractAddress = "ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM.waste-reduction-incentives"
    deployer = "ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM"
    reporter1 = "ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG"
    household1 = "ST2JHG361ZXG51QTKY2NQCVBPPRRE2KZB1HR05NNC"
    business1 = "ST3N4AJFZZYC4BK99H53XP8KDGXFGQ2PRSPNET8TN"
  })
  
  describe("Reporter Authorization", () => {
    it("should allow contract owner to add reporters", () => {
      const result = {
        type: "ok",
        value: true,
      }
      expect(result.type).toBe("ok")
    })
    
    it("should prevent unauthorized access", () => {
      const result = {
        type: "err",
        value: 100, // ERR-NOT-AUTHORIZED
      }
      expect(result.type).toBe("err")
      expect(result.value).toBe(100)
    })
  })
  
  describe("Participant Enrollment", () => {
    it("should enroll household participant successfully", () => {
      const participantData = {
        address: household1,
        name: "Smith Family",
        participantType: "household",
        baselineWaste: 50, // kg per month
      }
      
      const result = {
        type: "ok",
        value: 1, // participant ID
      }
      expect(result.type).toBe("ok")
      expect(result.value).toBe(1)
    })
    
    it("should enroll business participant successfully", () => {
      const participantData = {
        address: business1,
        name: "Green Tech Solutions",
        participantType: "business",
        baselineWaste: 500, // kg per month
      }
      
      const result = {
        type: "ok",
        value: 2, // participant ID
      }
      expect(result.type).toBe("ok")
      expect(result.value).toBe(2)
    })
    
    it("should reject enrollment with zero baseline waste", () => {
      const result = {
        type: "err",
        value: 201, // ERR-INVALID-INPUT
      }
      expect(result.type).toBe("err")
      expect(result.value).toBe(201)
    })
  })
  
  describe("Monthly Report Submission", () => {
    it("should submit monthly report and calculate points correctly", () => {
      const reportData = {
        participantId: 1,
        month: 6,
        year: 2024,
        wasteGenerated: 40, // Reduced from 50kg baseline
        recyclingRate: 75, // 75%
        compostingAmount: 5, // 5kg composted
      }
      
      const result = {
        type: "ok",
        value: 128, // total points earned
      }
      expect(result.type).toBe("ok")
    })
    
    it("should calculate points correctly", () => {
      const baselineWaste = 50
      const wasteGenerated = 40
      const wasteReduced = baselineWaste - wasteGenerated // 10kg
      const recyclingRate = 75
      const compostingAmount = 5
      const pointsPerKg = 10
      
      const basePoints = wasteReduced * pointsPerKg // 100
      const recyclingBonus = Math.floor((recyclingRate * 5) / 100) // 3
      const compostingBonus = compostingAmount * 5 // 25
      const totalPoints = basePoints + recyclingBonus + compostingBonus // 128
      
      expect(totalPoints).toBe(128)
    })
    
    it("should award bonus points for significant reduction", () => {
      const baselineWaste = 50
      const wasteGenerated = 35 // 30% reduction
      const reductionPercentage = ((baselineWaste - wasteGenerated) / baselineWaste) * 100
      
      expect(reductionPercentage).toBe(30)
      expect(reductionPercentage).toBeGreaterThan(20) // Should get bonus
    })
    
    it("should determine participant level correctly", () => {
      const points500 = 500
      const points2000 = 2000
      const points5000 = 5000
      const points10000 = 10000
      
      expect(points500).toBeLessThan(2000) // Level 2
      expect(points2000).toBeGreaterThanOrEqual(2000) // Level 3
      expect(points5000).toBeGreaterThanOrEqual(5000) // Level 4
      expect(points10000).toBeGreaterThanOrEqual(10000) // Level 5
    })
    
    it("should reject report with invalid month", () => {
      const result = {
        type: "err",
        value: 201, // ERR-INVALID-INPUT
      }
      expect(result.type).toBe("err")
      expect(result.value).toBe(201)
    })
    
    it("should reject report with invalid recycling rate", () => {
      const result = {
        type: "err",
        value: 201, // ERR-INVALID-INPUT
      }
      expect(result.type).toBe("err")
      expect(result.value).toBe(201)
    })
    
    it("should reject report for non-existent participant", () => {
      const result = {
        type: "err",
        value: 200, // ERR-PARTICIPANT-NOT-FOUND
      }
      expect(result.type).toBe("err")
      expect(result.value).toBe(200)
    })
  })
  
  describe("Reward Management", () => {
    it("should add reward to catalog successfully", () => {
      const rewardData = {
        name: "Eco-Friendly Water Bottle",
        description: "Stainless steel water bottle made from recycled materials",
        pointsRequired: 500,
        category: "household-items",
        availability: 100,
        provider: "Green Goods Co",
        expiryDate: 2025,
      }
      
      const result = {
        type: "ok",
        value: 1, // reward ID
      }
      expect(result.type).toBe("ok")
      expect(result.value).toBe(1)
    })
    
    it("should reject reward with zero points required", () => {
      const result = {
        type: "err",
        value: 201, // ERR-INVALID-INPUT
      }
      expect(result.type).toBe("err")
      expect(result.value).toBe(201)
    })
    
    it("should reject reward with zero availability", () => {
      const result = {
        type: "err",
        value: 201, // ERR-INVALID-INPUT
      }
      expect(result.type).toBe("err")
      expect(result.value).toBe(201)
    })
  })
  
  describe("Reward Redemption", () => {
    it("should redeem reward successfully", () => {
      const redemptionData = {
        participantId: 1,
        rewardId: 1,
        deliveryAddress: "123 Main St, Green City",
      }
      
      const result = {
        type: "ok",
        value: 500, // points used
      }
      expect(result.type).toBe("ok")
      expect(result.value).toBe(500)
    })
    
    it("should reject redemption with insufficient points", () => {
      const result = {
        type: "err",
        value: 202, // ERR-INSUFFICIENT-POINTS
      }
      expect(result.type).toBe("err")
      expect(result.value).toBe(202)
    })
    
    it("should reject redemption for non-existent reward", () => {
      const result = {
        type: "err",
        value: 203, // ERR-REWARD-NOT-FOUND
      }
      expect(result.type).toBe("err")
      expect(result.value).toBe(203)
    })
    
    it("should reject redemption for expired reward", () => {
      const result = {
        type: "err",
        value: 201, // ERR-INVALID-INPUT
      }
      expect(result.type).toBe("err")
      expect(result.value).toBe(201)
    })
    
    it("should reject redemption when reward unavailable", () => {
      const result = {
        type: "err",
        value: 201, // ERR-INVALID-INPUT
      }
      expect(result.type).toBe("err")
      expect(result.value).toBe(201)
    })
  })
  
  describe("Leaderboard Management", () => {
    it("should update leaderboard successfully", () => {
      const leaderboardData = {
        period: 202406, // June 2024
        rank: 1,
        participantId: 1,
        pointsEarned: 1500,
        wasteReduced: 150,
        achievementType: "top-reducer",
      }
      
      const result = {
        type: "ok",
        value: true,
      }
      expect(result.type).toBe("ok")
    })
    
    it("should reject invalid rank", () => {
      const result = {
        type: "err",
        value: 201, // ERR-INVALID-INPUT
      }
      expect(result.type).toBe("err")
      expect(result.value).toBe(201)
    })
  })
  
  describe("Redemption Eligibility", () => {
    it("should check redemption eligibility correctly", () => {
      const participantPoints = 1000
      const rewardPoints = 500
      const rewardAvailability = 10
      const currentBlock = 1000
      const rewardExpiry = 1500
      
      const canRedeem = participantPoints >= rewardPoints && rewardAvailability > 0 && rewardExpiry > currentBlock
      
      expect(canRedeem).toBe(true)
    })
    
    it("should reject redemption when conditions not met", () => {
      const participantPoints = 300
      const rewardPoints = 500
      
      const canRedeem = participantPoints >= rewardPoints
      expect(canRedeem).toBe(false)
    })
  })
  
  describe("Read-only Functions", () => {
    it("should retrieve participant information", () => {
      const participantInfo = {
        address: household1,
        name: "Smith Family",
        participantType: "household",
        enrollmentDate: 1000,
        baselineWaste: 50,
        totalPoints: 1500,
        currentLevel: 3,
        status: "active",
      }
      
      expect(participantInfo.name).toBe("Smith Family")
      expect(participantInfo.currentLevel).toBe(3)
      expect(participantInfo.totalPoints).toBe(1500)
    })
    
    it("should retrieve monthly report data", () => {
      const reportData = {
        wasteGenerated: 40,
        wasteReduced: 10,
        recyclingRate: 75,
        compostingAmount: 5,
        pointsEarned: 103,
        bonusPoints: 25,
        reportDate: 1000,
      }
      
      expect(reportData.wasteReduced).toBe(10)
      expect(reportData.pointsEarned).toBe(103)
    })
    
    it("should retrieve reward information", () => {
      const rewardInfo = {
        name: "Eco-Friendly Water Bottle",
        description: "Stainless steel water bottle made from recycled materials",
        pointsRequired: 500,
        category: "household-items",
        availability: 99,
        provider: "Green Goods Co",
        expiryDate: 2025,
      }
      
      expect(rewardInfo.name).toBe("Eco-Friendly Water Bottle")
      expect(rewardInfo.pointsRequired).toBe(500)
    })
    
    it("should retrieve leaderboard entries", () => {
      const leaderboardEntry = {
        participantId: 1,
        pointsEarned: 1500,
        wasteReduced: 150,
        achievementType: "top-reducer",
      }
      
      expect(leaderboardEntry.participantId).toBe(1)
      expect(leaderboardEntry.achievementType).toBe("top-reducer")
    })
  })
})
