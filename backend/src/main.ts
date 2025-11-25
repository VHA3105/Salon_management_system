/* eslint-disable prettier/prettier */
import 'dotenv/config';
import { NestFactory, Reflector } from '@nestjs/core';
import { AppModule } from './app.module';
import { ValidationPipe } from '@nestjs/common';
import { DocumentBuilder, SwaggerModule } from '@nestjs/swagger';
import { RolesGuard } from './common/guards/roles.guard';

async function bootstrap() {
  const app = await NestFactory.create(AppModule);
app.setGlobalPrefix('api');
app.enableCors(); // Bắt buộc cho Web frontend
app.setGlobalPrefix('api');
 
  const reflector = app.get(Reflector);
  app.useGlobalGuards(new RolesGuard(reflector));

  app.useGlobalPipes(new ValidationPipe({
    whitelist: true,
    forbidNonWhitelisted: true,
    transform: true,
  }));

  const config = new DocumentBuilder()
    .setTitle('Salon Management API')
    .setDescription('API docs')
    .setVersion('1.0')
    .addBearerAuth({ type: 'http', scheme: 'bearer', bearerFormat: 'JWT' }, 'access-token')
    .build();

  const document = SwaggerModule.createDocument(app, config);
  SwaggerModule.setup('api', app, document, {
    swaggerOptions: { persistAuthorization: true },
  });

  const port = process.env.PORT ? Number(process.env.PORT) : 3000;
  await app.listen(port);

  // log rõ ràng để thấy trên terminal
  const swaggerUrl = `${process.env.BASE_URL}/api`;
  console.log(`App running on: ${process.env.BASE_URL}`);
  console.log(`Swagger UI available at: ${swaggerUrl}`);

  // mở Swagger UI tự động và log callback (Windows/macOS/Linux)

}
bootstrap();
