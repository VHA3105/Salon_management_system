/*
  Warnings:

  - A unique constraint covering the columns `[User_ID,Time_Payroll]` on the table `PAYROLL_TOTAL` will be added. If there are existing duplicate values, this will fail.

*/
-- CreateIndex
CREATE UNIQUE INDEX "PAYROLL_TOTAL_User_ID_Time_Payroll_key" ON "PAYROLL_TOTAL"("User_ID", "Time_Payroll");
