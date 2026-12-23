//! Phiên bản sản phẩm `YY.M.DDNN`, có thể kèm `-beta.N` hoặc `-rc.N`
//! (`VERSIONING.md` mục 2).

use std::cmp::Ordering;

/// Bản thử nghiệm. Thứ tự khai là thứ tự so sánh: `beta` đứng trước `rc`.
#[derive(Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord)]
pub enum Pre {
    /// `-beta.N`.
    Beta(u32),
    /// `-rc.N`.
    Rc(u32),
}

/// Phiên bản đã đọc, so sánh được.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct Version {
    core: (u32, u32, u32),
    pre: Option<Pre>,
}

impl Version {
    /// Đọc một chuỗi phiên bản.
    ///
    /// Chặt có chủ đích: chuỗi đọc được ở đây còn đi vào URL và tên tệp, nên
    /// không nhận tiền tố `v`, khoảng trắng, dấu cộng hay ký tự ngoài ASCII.
    #[must_use]
    pub fn parse(text: &str) -> Option<Self> {
        if text.len() > 32 {
            return None;
        }
        let (core, pre) = match text.split_once('-') {
            Some((core, pre)) => (core, Some(parse_pre(pre)?)),
            None => (text, None),
        };
        let mut parts = core.split('.');
        let core = (
            number(parts.next()?)?,
            number(parts.next()?)?,
            number(parts.next()?)?,
        );
        if parts.next().is_some() {
            return None;
        }
        Some(Self { core, pre })
    }

    /// Có phải bản thử nghiệm không.
    #[must_use]
    pub fn is_pre(self) -> bool {
        self.pre.is_some()
    }
}

fn parse_pre(text: &str) -> Option<Pre> {
    let (kind, count) = text.split_once('.')?;
    let count = number(count)?;
    match kind {
        "beta" => Some(Pre::Beta(count)),
        "rc" => Some(Pre::Rc(count)),
        _ => None,
    }
}

fn number(text: &str) -> Option<u32> {
    let digits = !text.is_empty() && text.len() <= 9 && text.bytes().all(|b| b.is_ascii_digit());
    if digits { text.parse().ok() } else { None }
}

impl PartialOrd for Version {
    fn partial_cmp(&self, other: &Self) -> Option<Ordering> {
        Some(self.cmp(other))
    }
}

impl Ord for Version {
    fn cmp(&self, other: &Self) -> Ordering {
        self.core
            .cmp(&other.core)
            .then_with(|| match (self.pre, other.pre) {
                (None, None) => Ordering::Equal,
                // Bản chính thức mới hơn mọi bản thử cùng gốc.
                (None, Some(_)) => Ordering::Greater,
                (Some(_), None) => Ordering::Less,
                (Some(a), Some(b)) => a.cmp(&b),
            })
    }
}

#[cfg(test)]
mod tests {
    use super::Version;

    fn v(text: &str) -> Version {
        Version::parse(text).unwrap_or_else(|| panic!("phải đọc được {text}"))
    }

    #[test]
    fn thu_tu_theo_ngay_va_ban_thu() {
        let tang_dan = [
            "0.1.0",
            "26.9.3001",
            "26.12.2301-beta.1",
            "26.12.2301-beta.2",
            "26.12.2301-beta.10",
            "26.12.2301-rc.1",
            "26.12.2301",
            "26.12.2302",
            "27.1.0101",
        ];
        for cap in tang_dan.windows(2) {
            assert!(v(cap[0]) < v(cap[1]), "{} phải nhỏ hơn {}", cap[0], cap[1]);
        }
    }

    #[test]
    fn chuoi_la_bi_tu_choi() {
        for text in [
            "",
            "26.12",
            "26.12.2301.1",
            "v26.12.2301",
            " 26.12.2301",
            "26.12.2301 ",
            "26..2301",
            "26.12.2301-",
            "26.12.2301-beta",
            "26.12.2301-beta.",
            "26.12.2301-alpha.1",
            "26.12.2301-beta.1.2",
            "26.12.+301",
            "26.12.-301",
            "26.12.../../x",
            "26.12.2301/..",
            "26.12.٢٣٠١",
            "99999999999.1.1",
        ] {
            assert!(Version::parse(text).is_none(), "{text:?} phải bị từ chối");
        }
    }
}
