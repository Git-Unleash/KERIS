import { JwtPayload } from './jwt-payload'; // create an interface for your payload if you want

declare module 'express-serve-static-core' {
  interface Request {
    user?: JwtPayload; // or `any` if you don’t want strict typing
  }
}
