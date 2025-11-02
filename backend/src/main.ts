/* eslint-disable prettier/prettier */
import 'dotenv/config';
import { NestFactory } from '@nestjs/core';
import { AppModule } from './app.module';
import { ValidationPipe } from '@nestjs/common';
import { DocumentBuilder, SwaggerModule } from '@nestjs/swagger';
import { exec } from 'child_process';

async function bootstrap() {
  const app = await NestFactory.create(AppModule);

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
  const baseUrl = (await app.getUrl()).replace(/\/$/, '');
  const swaggerUrl = `${baseUrl}/api`;
  console.log(`App running on: ${baseUrl}`);
  console.log(`Swagger UI available at: ${swaggerUrl}`);

  // mở Swagger UI tự động và log callback (Windows/macOS/Linux)
  const cmd = process.platform === 'win32'
    ? `start "" "${swaggerUrl}"`
    : process.platform === 'darwin'
      ? `open "${swaggerUrl}"`
      : `xdg-open "${swaggerUrl}"`;

  exec(cmd, (err, stdout, stderr) => {
    if (err) {
      console.warn('Failed to open browser for Swagger UI:', err);
    } else {
      console.log('Opened browser for Swagger UI');
      if (stdout) console.log('stdout:', stdout);
      if (stderr) console.log('stderr:', stderr);
    }
  });
}
bootstrap();
