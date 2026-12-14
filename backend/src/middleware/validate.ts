import { NextFunction, Request, Response } from 'express';
import { ZodError, ZodSchema } from 'zod';
import { Errors } from '../utils/errors';

type RequestPart = 'body' | 'query' | 'params';

export function validate(schema: ZodSchema, part: RequestPart = 'body') {
  return (req: Request, _res: Response, next: NextFunction): void => {
    try {
      const parsed = schema.parse(req[part]);
      if (part === 'body') {
        req.body = parsed;
      } else if (part === 'query') {
        req.query = parsed as typeof req.query;
      } else {
        req.params = parsed as typeof req.params;
      }
      next();
    } catch (err) {
      if (err instanceof ZodError) {
        const fieldErrors = err.errors.map((e) => ({
          field: e.path.join('.'),
          message: e.message,
        }));
        next(Errors.validation(fieldErrors));
        return;
      }
      next(err);
    }
  };
}
