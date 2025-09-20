import { Controller, Post, Res } from '@nestjs/common';
import { v4 as uuidv4 } from 'uuid';
import type { Response } from 'express'; // <-- This is the corrected line

@Controller('users')
export class UsersController {
  @Post('anonymous')
  createAnonymousUser(@Res() res: Response) {
    const userId = uuidv4();
    return res.status(201).json({ userId });
  }
}