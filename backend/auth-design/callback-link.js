export const confirmationPath = '/auth/email-confirmed';
export const recoveryPath = '/auth/reset-password';
export const signInLink = 'com.example.finmanage://auth/email-confirmed';
export const authCodePattern = /^[A-Za-z0-9_-]{1,128}$/;

export function appLinkForCallback(path, query, fragment = new URLSearchParams()) {
  if (path !== confirmationPath && path !== recoveryPath) return null;
  const codes = query.getAll('code');
  const [code] = codes;
  if (codes.length !== 1 || !authCodePattern.test(code) ||
      [query, fragment].some((params) => params.has('error') || params.has('error_code'))) {
    return null;
  }

  // Confirmation does not create an app session. Recovery requires the
  // verifier kept by the Flutter app that requested the reset.
  return path === confirmationPath
    ? signInLink
    : 'com.example.finmanage://auth/reset?' + new URLSearchParams({ code });
}
