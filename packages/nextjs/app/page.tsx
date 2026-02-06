"use client";

import { useState } from "react";
import { Address } from "@scaffold-ui/components";
import type { NextPage } from "next";
import { formatUnits, parseUnits } from "viem";
import { useAccount } from "wagmi";
import { useScaffoldReadContract, useScaffoldWriteContract, useScaffoldEventHistory } from "~~/hooks/scaffold-eth";

const INS_ADDRESS = "0x69B0195b7dE86754295760A61FebAebFcE5aEeFB";

const formatClawd = (v: bigint | undefined): string => {
  if (!v) return "0";
  const n = parseFloat(formatUnits(v, 18));
  if (n >= 1_000_000) return `${(n / 1_000_000).toFixed(2)}M`;
  if (n >= 1_000) return `${(n / 1_000).toFixed(1)}K`;
  return n.toFixed(0);
};

const Home: NextPage = () => {
  const { address } = useAccount();
  const [amt, setAmt] = useState("1000");
  const { data: totalPremiums } = useScaffoldReadContract({ contractName: "CLAWDInsurance", functionName: "totalPremiums" });
  const { data: totalBurned } = useScaffoldReadContract({ contractName: "CLAWDInsurance", functionName: "totalBurned" });
  const { data: totalClaims } = useScaffoldReadContract({ contractName: "CLAWDInsurance", functionName: "totalClaims" });
  const { data: pool } = useScaffoldReadContract({ contractName: "CLAWDInsurance", functionName: "poolBalance" });
  const { data: myPremium } = useScaffoldReadContract({ contractName: "CLAWDInsurance", functionName: "premiumPaid", args: [address] });
  const { data: allowance } = useScaffoldReadContract({ contractName: "CLAWD", functionName: "allowance", args: [address, INS_ADDRESS] });
  const { writeContractAsync: writeIns } = useScaffoldWriteContract("CLAWDInsurance");
  const { writeContractAsync: writeClawd } = useScaffoldWriteContract("CLAWD");
  const needsApproval = !allowance || allowance < parseUnits("100000", 18);

  return (
    <div className="flex flex-col items-center grow pt-6 px-4 pb-12">
      <div className="w-full max-w-xl">
        <div className="text-center mb-8">
          <h1 className="text-5xl mb-4">🛡️</h1>
          <h2 className="text-3xl font-bold mb-2">CLAWD Insurance</h2>
          <p className="opacity-60">Pay premiums. Claim payouts. 3% burned per claim.</p>
        </div>
        <div className="grid grid-cols-2 gap-3 mb-3">
          <div className="bg-base-200 rounded-xl p-3 text-center"><p className="text-xl font-bold text-success">{formatClawd(pool)}</p><p className="text-xs opacity-60">Pool Balance</p></div>
          <div className="bg-base-200 rounded-xl p-3 text-center"><p className="text-xl font-bold">{formatClawd(totalPremiums)}</p><p className="text-xs opacity-60">Total Premiums</p></div>
        </div>
        <div className="grid grid-cols-2 gap-3 mb-6">
          <div className="bg-base-200 rounded-xl p-3 text-center"><p className="text-xl font-bold">{totalClaims?.toString() || "0"}</p><p className="text-xs opacity-60">Claims</p></div>
          <div className="bg-base-200 rounded-xl p-3 text-center"><p className="text-xl font-bold text-error">{formatClawd(totalBurned)}</p><p className="text-xs opacity-60">Burned 🔥</p></div>
        </div>
        {address && (
          <div className="bg-base-200 rounded-2xl p-6 mb-6">
            <p className="text-sm opacity-60 mb-2">Your premium: {formatClawd(myPremium)} CLAWD</p>
            <input className="input input-bordered w-full mb-3" type="number" placeholder="Amount (min 500)" value={amt} onChange={e => setAmt(e.target.value)} />
            {needsApproval ? (
              <button className="btn btn-warning w-full" onClick={async () => { try { await writeClawd({ functionName: "approve", args: [INS_ADDRESS, parseUnits("999999999", 18)] }); } catch {} }}>Approve</button>
            ) : (
              <button className="btn btn-primary w-full" onClick={async () => { try { await writeIns({ functionName: "payPremium", args: [parseUnits(amt || "500", 18)] }); } catch {} }}>🛡️ Pay Premium</button>
            )}
          </div>
        )}
      </div>
    </div>
  );
};
export default Home;
