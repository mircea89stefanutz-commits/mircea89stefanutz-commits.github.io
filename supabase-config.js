/* Public client configuration only. Never place service-role or secret keys here.
 * A deployment may define window.ZIDAVO_SUPABASE_CONFIG before this file is loaded.
 * If it does not, the production project remains the safe default.
 */
(() => {
  const supplied = window.ZIDAVO_SUPABASE_CONFIG;
  const config = supplied || {
    url: 'https://ecjssjrjhhykhkshmbyf.supabase.co',
    publishableKey: 'sb_publishable_3sVdGP9coiKUpvHtqP0nxw_PHiR2kMD'
  };
  const validUrl = typeof config.url === 'string' &&
    /^https:\/\/[a-z0-9-]+\.supabase\.co$/.test(config.url);
  const validKey = typeof config.publishableKey === 'string' &&
    config.publishableKey.startsWith('sb_publishable_');
  if (!validUrl || !validKey) {
    throw new Error('Invalid ZIDAVO Supabase public configuration.');
  }
  window.ZIDAVO_SUPABASE_CONFIG = Object.freeze({
    url: config.url,
    publishableKey: config.publishableKey
  });
})();
