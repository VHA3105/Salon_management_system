/* eslint-disable prettier/prettier */
import { ApiProperty } from "@nestjs/swagger";
import { IsNotEmpty, IsOptional, Min, IsBoolean, IsEnum, IsInt, IsNumber } from 'class-validator';


export enum PaymentMethod {
    CASH = 'CASH',           // Tiền mặt
    BANK_TRANSFER = 'BANK_TRANSFER', // Chuyển khoản
    CREDIT_CARD = 'CREDIT_CARD',     // Thẻ tín dụng
    E_WALLET = 'E_WALLET'            // Ví điện tử (Momo, etc.)
}
export class CreatePaymentDto {

    @ApiProperty({ example: 1, description: 'ID của hóa đơn cần thanh toán' })
    @IsInt()
    @IsNotEmpty()
    billId: number; // Thanh toán cho hóa đơn nào

    @ApiProperty({ example: 50000, description: 'Tổng số tiền thanh toán' })
    @IsNumber()
    @IsNotEmpty()
    @Min(0)
    total: number; // Số tiền thanh toán

    @ApiProperty({ enum: PaymentMethod })
    @IsEnum(PaymentMethod)
    @IsNotEmpty()
    method: PaymentMethod; // Phương thức

    @ApiProperty({ example: false, description: 'Xác định đây có phải là khoản hoàn trả hay không', required: false })
    @IsBoolean()
    @IsOptional()
    isRefund?: boolean;
}
