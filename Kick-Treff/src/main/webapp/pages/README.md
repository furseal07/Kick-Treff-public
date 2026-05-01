# 페이지별 CSS 폴더

## 언제 여기에 파일을 추가하나요?

공통 컴포넌트(`bs-btn`, `match-card`, `team-card` 등)로 해결 안 되는 **페이지 고유 스타일**이 필요할 때만 추가합니다.

대부분의 페이지는 공통 CSS만으로 충분합니다.

## 작성 규칙

### 1. 파일명 = 도메인-기능

좋은 예:
- `auth.css` (로그인/회원가입 공통)
- `dashboard.css` (사용자 대시보드)
- `match-list.css` (매치 목록)
- `team-detail.css` (팀 상세)
- `admin.css` (관리자 페이지 전용)

### 2. CSS 클래스 prefix 필수

다른 페이지와 클래스 이름이 충돌하지 않게 prefix 사용:

좋은 예:
```css
.dashboard-widget { ... }
.dashboard-widget__title { ... }
.match-list-filter { ... }
.admin-sidebar { ... }
```

나쁜 예 (다른 페이지와 충돌 가능):
```css
.widget { ... }
.title { ... }
.filter { ... }
```

### 3. 색상은 무조건 CSS 변수로

`01-base.css`에 정의된 변수만 사용:

좋은 예:
```css
.dashboard-widget {
  background: var(--bs-black-90);
  border: 1px solid var(--bs-border);
  color: var(--bs-white);
}
```

나쁜 예 (PR 거절):
```css
.dashboard-widget {
  background: #111111;     /* ❌ 하드코딩 금지 */
  border: 1px solid #2E2E2E;
  color: #FFFFFF;
}
```

## 사용법

JSP 파일 맨 위에 `pageCss` 변수만 지정하면 자동 로드됩니다:

```jsp
<c:set var="pageTitle" value="대시보드" />
<c:set var="activeNav" value="home" />
<c:set var="pageCss" value="dashboard.css" />   <!-- 이 줄 추가 -->

<%@ include file="/WEB-INF/views/common/header.jsp" %>
  ...본문...
<%@ include file="/WEB-INF/views/common/footer.jsp" %>
```
