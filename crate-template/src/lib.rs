#![doc = include_str!("../README.md")]

/// Adds two numbers.
///
/// Returns `None` if the sum overflows `u64`.
///
/// ```
/// assert_eq!({{crate_name}}::add(1, 2), Some(3));
/// assert_eq!({{crate_name}}::add(u64::MAX, 1), None);
/// ```
#[must_use]
pub const fn add(left: u64, right: u64) -> Option<u64> {
    left.checked_add(right)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn adds() {
        assert_eq!(add(2, 2), Some(4), "small sums fit in u64");
    }

    #[test]
    fn reports_overflow() {
        assert_eq!(add(u64::MAX, 1), None, "overflow is reported as None");
    }
}
