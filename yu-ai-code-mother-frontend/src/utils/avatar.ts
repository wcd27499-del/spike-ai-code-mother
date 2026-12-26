export function getDiceBearAvatar(seed: string, style = 'avataaars-neutral'): string {
  return `https://api.dicebear.com/9.x/${style}/svg?seed=${encodeURIComponent(seed)}`
}

export function getAvatarUrl(seed?: string, existingUrl?: string): string {
  if (existingUrl) return existingUrl
  return getDiceBearAvatar(seed || 'default')
}
