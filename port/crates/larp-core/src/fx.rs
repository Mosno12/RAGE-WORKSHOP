//! Zero-dependency fast non-cryptographic hashers for internal keys.
//!
//! * [`FxHasher`] / [`FxHashMap`] / [`FxHashSet`]: 64-bit multiplicative
//!   hashing with 8/4/2/1-byte chunked `write(&[u8])` and high-to-low folding
//!   (`h ^ (h >> 32)`) in [`Hasher::finish`] so 16- and 64-byte-aligned
//!   pointers spread uniformly across SwissTable low-bit buckets as well as
//!   top-7-bit `H2` tags.
//! * [`IdentityHasher64`] / [`IdentityHashMap`] / [`IdentityHashSet`]:
//!   pass-through 64-bit hasher strictly for pre-hashed cryptographic digests
//!   (such as BLAKE3 `[u8; 16]` / `[u8; 32]`).

use std::collections::{HashMap, HashSet};
use std::hash::{BuildHasherDefault, Hasher};

const K: u64 = 0x517c_c1b7_2722_0a95;

/// Fast 64-bit non-cryptographic hasher for internal pointers, handles,
/// integer keys, and small fixed-size POD tuples/arrays.
#[derive(Default, Clone, Copy, Debug)]
pub struct FxHasher {
    hash: u64,
}

impl FxHasher {
    #[inline]
    pub const fn new() -> Self {
        Self { hash: 0 }
    }

    #[inline]
    fn add_word(&mut self, word: u64) {
        self.hash = (self.hash.rotate_left(5) ^ word).wrapping_mul(K);
    }
}

impl Hasher for FxHasher {
    #[inline]
    fn write(&mut self, mut bytes: &[u8]) {
        while let Some((chunk, rest)) = bytes.split_first_chunk::<8>() {
            self.add_word(u64::from_ne_bytes(*chunk));
            bytes = rest;
        }
        if let Some((chunk, rest)) = bytes.split_first_chunk::<4>() {
            self.add_word(u64::from(u32::from_ne_bytes(*chunk)));
            bytes = rest;
        }
        if let Some((chunk, rest)) = bytes.split_first_chunk::<2>() {
            self.add_word(u64::from(u16::from_ne_bytes(*chunk)));
            bytes = rest;
        }
        if let Some(&b) = bytes.first() {
            self.add_word(u64::from(b));
        }
    }

    #[inline]
    fn write_u8(&mut self, i: u8) {
        self.add_word(u64::from(i));
    }

    #[inline]
    fn write_u16(&mut self, i: u16) {
        self.add_word(u64::from(i));
    }

    #[inline]
    fn write_u32(&mut self, i: u32) {
        self.add_word(u64::from(i));
    }

    #[inline]
    fn write_u64(&mut self, i: u64) {
        self.add_word(i);
    }

    #[inline]
    fn write_u128(&mut self, i: u128) {
        self.add_word(i as u64);
        self.add_word((i >> 64) as u64);
    }

    #[inline]
    fn write_usize(&mut self, i: usize) {
        self.add_word(i as u64);
    }

    #[inline]
    fn finish(&self) -> u64 {
        let h = self.hash;
        h ^ (h >> 32)
    }
}

/// [`BuildHasherDefault`] for [`FxHasher`].
pub type FxBuildHasher = BuildHasherDefault<FxHasher>;

/// [`HashMap`] using [`FxBuildHasher`]. Only for internal/trusted keys.
pub type FxHashMap<K, V> = HashMap<K, V, FxBuildHasher>;

/// [`HashSet`] using [`FxBuildHasher`]. Only for internal/trusted keys.
pub type FxHashSet<K> = HashSet<K, FxBuildHasher>;

/// Pass-through 64-bit hasher strictly for pre-hashed cryptographic digests
/// (e.g. BLAKE3 `[u8; 16]` or `[u8; 32]`). Never use on integers or untrusted
/// keys.
#[derive(Default, Clone, Copy, Debug)]
pub struct IdentityHasher64 {
    hash: u64,
}

impl IdentityHasher64 {
    #[inline]
    pub const fn new() -> Self {
        Self { hash: 0 }
    }
}

impl Hasher for IdentityHasher64 {
    #[inline]
    fn write(&mut self, bytes: &[u8]) {
        if let Some((first, _)) = bytes.split_first_chunk::<8>() {
            // Fixed-size cryptographic digests (`[u8; 16]` / `[u8; 32]`) are
            // preceded by std's `write_length_prefix(len)` -> `write_usize(len)`;
            // overwrite directly with the first 8 digest bytes for true 0-op pass-through.
            self.hash = u64::from_ne_bytes(*first);
        } else {
            let mut buf = [0u8; 8];
            buf[..bytes.len()].copy_from_slice(bytes);
            self.hash = self.hash.rotate_left(5) ^ u64::from_ne_bytes(buf);
        }
    }

    #[inline]
    fn write_u64(&mut self, i: u64) {
        self.hash = self.hash.rotate_left(5) ^ i;
    }

    #[inline]
    fn write_u32(&mut self, i: u32) {
        self.hash = (self.hash.rotate_left(5) ^ u64::from(i)).wrapping_mul(K);
    }

    #[inline]
    fn write_usize(&mut self, i: usize) {
        self.write_u64(i as u64);
    }

    #[inline]
    fn finish(&self) -> u64 {
        self.hash
    }
}

/// [`BuildHasherDefault`] for [`IdentityHasher64`].
pub type IdentityHash64 = BuildHasherDefault<IdentityHasher64>;

/// [`HashMap`] using [`IdentityHash64`] strictly for pre-hashed digests.
pub type IdentityHashMap<K, V> = HashMap<K, V, IdentityHash64>;

/// [`HashSet`] using [`IdentityHash64`] strictly for pre-hashed digests.
pub type IdentityHashSet<K> = HashSet<K, IdentityHash64>;

#[cfg(test)]
mod tests {
    use super::*;
    use std::hash::{BuildHasher, Hash};

    #[test]
    fn aligned_64b_pointers_spread_uniformly_across_low_6_bits() {
        let builder = FxBuildHasher::default();
        let base: usize = 0x0000_0200_1234_0000;
        let mut buckets = [0u32; 64];
        let count = 64 * 16;
        for i in 0..count {
            let ptr = base + i * 64;
            let h = builder.hash_one(ptr);
            buckets[(h & 0x3F) as usize] += 1;
        }
        // Expected mean is 16 per bucket (unmixed FxHash collapses all 1024
        // 64B-aligned pointers into bucket 0).
        for (bucket, &hits) in buckets.iter().enumerate() {
            assert!(
                (8..=24).contains(&hits),
                "64B-aligned pointers must spread uniformly across low-6-bit bucket {bucket} (got {hits})"
            );
        }
    }

    #[test]
    fn aligned_16b_pointers_hit_all_low_6_bits() {
        let builder = FxBuildHasher::default();
        let base: usize = 0x0000_01a0_0000_0000;
        let mut buckets = [0u32; 64];
        for i in 0..(64 * 16) {
            let h = builder.hash_one(base + i * 16);
            buckets[(h & 0x3F) as usize] += 1;
        }
        for (bucket, &hits) in buckets.iter().enumerate() {
            assert!(
                (8..=24).contains(&hits),
                "16B-aligned pointers must populate low-6-bit bucket {bucket} uniformly (got {hits})"
            );
        }
    }

    #[test]
    fn u32_14_hashes_in_seven_u64_words_not_byte_by_byte() {
        let key: [u32; 14] = [
            0x0102_0304,
            0x0506_0708,
            0x1112_1314,
            0x1516_1718,
            0x2122_2324,
            0x2526_2728,
            0x3132_3334,
            0x3536_3738,
            0x4142_4344,
            0x4546_4748,
            0x5152_5354,
            0x5556_5758,
            0x6162_6364,
            0x6566_6768,
        ];

        let mut via_slice = FxHasher::new();
        key.hash(&mut via_slice);

        // Compute the exact 7-word (56B / 8B) reference directly (matching std's
        // length-prefixed slice hashing for `[u32; 14]` via `write(&[u8; 56])`).
        let mut via_words = FxHasher::new();
        via_words.write_usize(key.len());
        for pair in key.chunks_exact(2) {
            let lo = pair[0].to_ne_bytes();
            let hi = pair[1].to_ne_bytes();
            let word = u64::from_ne_bytes([
                lo[0], lo[1], lo[2], lo[3], hi[0], hi[1], hi[2], hi[3],
            ]);
            via_words.write_u64(word);
        }
        assert_eq!(
            via_slice.finish(),
            via_words.finish(),
            "[u32; 14] must hash as 7 u64 words (plus length prefix)"
        );

        // Distinct single-word flip must change the hash.
        let mut tweaked = key;
        tweaked[13] ^= 1;
        let mut h2 = FxHasher::new();
        tweaked.hash(&mut h2);
        assert_ne!(via_slice.finish(), h2.finish());
    }

    #[test]
    fn write_handles_all_tail_lengths() {
        let builder = FxBuildHasher::default();
        let data = [1u8, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15];
        let mut prev = builder.hash_one(&data[..0]);
        for len in 1..=data.len() {
            let h = builder.hash_one(&data[..len]);
            assert_ne!(h, prev, "prefix of length {len} collided with {}", len - 1);
            prev = h;
        }
    }

    #[test]
    fn identity_hasher_extracts_first_8_bytes_of_digest() {
        let digest16: [u8; 16] = [
            0x11, 0x22, 0x33, 0x44, 0x55, 0x66, 0x77, 0x88, 0x99, 0xaa, 0xbb, 0xcc, 0xdd, 0xee,
            0xff, 0x00,
        ];
        let digest32: [u8; 32] = [0xa5; 32];
        let builder = IdentityHash64::default();
        assert_eq!(
            builder.hash_one(digest16),
            u64::from_ne_bytes(digest16[..8].try_into().unwrap())
        );
        assert_eq!(
            builder.hash_one(digest32),
            u64::from_ne_bytes(digest32[..8].try_into().unwrap())
        );
    }

    #[test]
    fn map_and_set_roundtrip() {
        let mut map: FxHashMap<(u64, [u32; 14]), usize> = FxHashMap::default();
        let key = (0xdead_beef, [7u32; 14]);
        map.insert(key, 42);
        assert_eq!(map.get(&key), Some(&42));

        let mut set: IdentityHashSet<[u8; 16]> = IdentityHashSet::default();
        let d = [0x3c; 16];
        assert!(set.insert(d));
        assert!(set.contains(&d));
    }
}
