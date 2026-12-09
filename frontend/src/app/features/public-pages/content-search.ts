/** Case-insensitive "every word appears somewhere in the fields" match; an empty query matches all. */
export function matchesQuery(query: string, ...fields: ReadonlyArray<string | null>): boolean {
  const words = query.trim().toLocaleLowerCase().split(/\s+/).filter(Boolean);
  if (words.length === 0) return true;
  const haystack = fields
    .filter((field): field is string => !!field)
    .join(' ')
    .toLocaleLowerCase();
  return words.every((word) => haystack.includes(word));
}
