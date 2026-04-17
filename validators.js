import { z } from 'zod';

/**
 * Validation schema for /register and /login request bodies.
 *
 * TODO (DECISION #1 — you write this):
 *   Define the password rules. This shapes the security posture AND the UX
 *   of every user who signs up. There are real trade-offs:
 *
 *   Option A — Strict: min 12 chars, require upper+lower+digit+symbol.
 *     ✅ Higher entropy per character
 *     ❌ Users pick predictable patterns like "Password1!" that satisfy rules
 *        but are in every breach corpus
 *
 *   Option B — NIST 800-63B style: min 8 chars, NO composition rules,
 *     reject common/breached passwords via a list.
 *     ✅ Modern best practice (NIST SP 800-63B §5.1.1)
 *     ✅ Better UX — long passphrases welcomed
 *     ❌ Needs a breached-password list to be effective
 *
 *   Option C — Simple: min 8 chars, that's it.
 *     ✅ Simplest, easiest to ship
 *     ❌ Allows "12345678"
 *
 *   Write the `password` field below. Keep it 1–5 lines.
 *   Email is already done as a reference.
 */
export const credentialsSchema = z.object({
  email: z.string().trim().toLowerCase().email(),
  password: z.string().min(8, 'Password must be at least 8 characters'),
});

export const registerSchema = credentialsSchema.extend({
  name: z.string().trim().min(1, 'Name is required').max(100),
});

export function parseRegister(body) {
  const result = registerSchema.safeParse(body);
  if (!result.success) {
    return { error: result.error.issues[0]?.message ?? 'Invalid input' };
  }
  return { data: result.data };
}

/**
 * Tiny helper so routes stay flat.
 * Returns { data } on success or { error } with a user-friendly message.
 */
export function parseCredentials(body) {
  const result = credentialsSchema.safeParse(body);
  if (!result.success) {
    return { error: result.error.issues[0]?.message ?? 'Invalid input' };
  }
  return { data: result.data };
}
