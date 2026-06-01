package kr.team.action;

import java.io.File;
import java.util.UUID;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.Part;

import kr.controller.Action;
import kr.team.dao.ClubDAO;
import kr.team.vo.ClubVO;
import kr.util.AuthUtil;

/**
 * LDR-TEAM-02.02 팀 정보 수정 처리
 *
 * URL  : /user/team/update.do  (POST)
 * 성공 : /user/team/detail.do?club_num=...  (redirect)
 * 실패 : updateForm.jsp (forward, errorMsg attribute 포함)
 *
 * 수정 가능 항목 (요구사항 정의서 LDR-TEAM-02.02)
 *   - descri     : 팀 소개 (최대 500자)
 *   - photo      : 팀 로고 이미지 (jpg/jpeg/png, 최대 5MB)
 *   - region     : 활동 지역 (sido + sigungu 2단계)
 *   - status     : 모집 상태 (1=모집중, 2=모집마감)
 *   - max_number : 최대 인원 (현재 멤버 수 이상)
 *
 * 수정 불가 항목
 *   - name (팀명), created_at (생성일), user_num (팀장)
 *
 * 이미지 처리 규칙
 *   - 새 파일 업로드 → 기존 파일 삭제 후 교체
 *   - removePhoto=Y   → 로고 제거 (null 저장)
 *   - 변경 없음       → 기존 경로 그대로 유지 (hidden: currentPhoto)
 */
public class ClubUpdateAction implements Action {

    private static final long MAX_PHOTO_SIZE = 5L * 1024 * 1024; // 5 MB

    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {

        request.setCharacterEncoding("UTF-8");

        // ── 1. 로그인 체크 ───────────────────────────────────────────────
        if (!AuthUtil.isLogin(request)) {
            return AuthUtil.loginRequired(request);
        }

        int userNum = AuthUtil.getLoginUserNum(request);
        if (userNum <= 0) {
            return AuthUtil.loginRequired(request);
        }

        // ── 2. club_num 파싱 ──────────────────────────────────────────────
        int clubNum = parseInt(request.getParameter("club_num"), 0);
        if (clubNum <= 0) {
            request.setAttribute("alertMsg", "잘못된 요청입니다.");
            request.setAttribute("redirectUrl", request.getContextPath() + "/user/dashboard.do");
            return "common/alert.jsp";
        }

        // ── 3. 클럽 조회 및 팀장 권한 확인 ──────────────────────────────
        ClubDAO dao = ClubDAO.getInstance();
        ClubVO existing = dao.getClub(clubNum);

        if (existing == null) {
            request.setAttribute("alertMsg", "존재하지 않는 클럽입니다.");
            request.setAttribute("redirectUrl", request.getContextPath() + "/user/team/list.do");
            return "common/alert.jsp";
        }

        if (!dao.isClubLeader(clubNum, userNum)) {
            request.setAttribute("alertMsg", "팀 정보 수정은 팀장만 가능합니다.");
            request.setAttribute("redirectUrl",
                    request.getContextPath() + "/user/team/detail.do?club_num=" + clubNum);
            return "common/alert.jsp";
        }

        // ── 4. 폼 파라미터 수집 ──────────────────────────────────────────
        String sido    = trim(request.getParameter("sido"));
        String sigungu = trim(request.getParameter("sigungu"));
        String region  = (sido.length() > 0 && sigungu.length() > 0)
                         ? sido + " " + sigungu
                         : trim(request.getParameter("region"));

        String descri        = trim(request.getParameter("descri"));
        int    maxNumber     = parseInt(request.getParameter("max_number"), existing.getMaxNumber());
        int    status        = parseInt(request.getParameter("status"), existing.getStatus());
        String removePhoto   = trim(request.getParameter("removePhoto"));   // "Y" 이면 로고 삭제
        String currentPhoto  = trim(request.getParameter("currentPhoto"));  // 기존 경로 (hidden)

        // ── 5. 최대 인원 하한 체크 ───────────────────────────────────────
        int memberCount = dao.getClubMemberCount(clubNum);

        // ── 6. 유효성 검사 ────────────────────────────────────────────────
        String errorMsg = validate(region, descri, maxNumber, memberCount, status);

        if (errorMsg != null) {
            // 실패 시 폼 다시 렌더링
            existing.setRegion(region);
            existing.setDescri(descri);
            existing.setMaxNumber(maxNumber);
            existing.setStatus(status);

            request.setAttribute("club", existing);
            request.setAttribute("memberCount", memberCount);
            request.setAttribute("errorMsg", errorMsg);
            return "user/team/updateForm.jsp";
        }

        // ── 7. 이미지 처리 ────────────────────────────────────────────────
        String newPhotoPath = resolvePhotoPath(request, removePhoto, currentPhoto, clubNum, userNum);
        // resolvePhotoPath가 기존 파일을 교체했다면 이전 파일은 내부에서 이미 삭제됨

        // ── 8. VO 구성 ────────────────────────────────────────────────────
        ClubVO updated = new ClubVO();
        updated.setClubNum(clubNum);
        updated.setUserNum(userNum);       // WHERE 조건용 (이중 팀장 확인)
        updated.setRegion(region);
        updated.setDescri(descri);
        updated.setMaxNumber(maxNumber);
        updated.setStatus(status);
        updated.setPhoto(newPhotoPath);    // null 가능 (로고 삭제)

        // ── 9. DB 업데이트 ────────────────────────────────────────────────
        dao.updateClub(updated);

        // ── 10. 성공 리다이렉트 ───────────────────────────────────────────
        return "redirect:/user/team/detail.do?club_num=" + clubNum + "&updated=1";
    }

    // ─────────────────────────────────────────────────────────────────────
    // 유효성 검사
    // ─────────────────────────────────────────────────────────────────────

    private String validate(String region, String descri, int maxNumber,
                            int memberCount, int status) {

        if (isBlank(region)) {
            return "활동 지역을 선택하세요.";
        }

        if (isBlank(descri)) {
            return "클럽 소개를 입력하세요.";
        }

        if (descri.length() > 500) {
            return "클럽 소개는 최대 500자까지 입력할 수 있습니다.";
        }

        if (maxNumber < 2 || maxNumber > 99) {
            return "인원 제한은 2명 이상 99명 이하로 설정하세요.";
        }

        if (maxNumber < memberCount) {
            return "최대 인원(" + maxNumber + "명)은 현재 팀원 수(" + memberCount + "명)보다 작을 수 없습니다.";
        }

        if (status != 1 && status != 2) {
            return "모집 상태 값이 올바르지 않습니다.";
        }

        return null;
    }

    // ─────────────────────────────────────────────────────────────────────
    // 이미지 경로 결정
    // ─────────────────────────────────────────────────────────────────────

    /**
     * @return 최종 저장할 photo 경로 (null = 로고 없음)
     */
    private String resolvePhotoPath(HttpServletRequest request,
                                    String removePhoto,
                                    String currentPhoto,
                                    int clubNum,
                                    int userNum) throws Exception {

        Part part = getFilePart(request);

        // 새 파일 업로드가 있으면 교체
        if (part != null && part.getSize() > 0) {
            String newPath = saveClubLogo(request, part, clubNum, userNum);

            // 기존 파일 삭제 (새 파일 저장 성공 후)
            if (!isBlank(currentPhoto) && currentPhoto.startsWith("/uploads/club/")) {
                deleteFile(request, currentPhoto);
            }

            return newPath;
        }

        // 로고 삭제 요청
        if ("Y".equalsIgnoreCase(removePhoto)) {
            if (!isBlank(currentPhoto) && currentPhoto.startsWith("/uploads/club/")) {
                deleteFile(request, currentPhoto);
            }
            return null;
        }

        // 변경 없음 → 기존 경로 유지
        return isBlank(currentPhoto) ? null : currentPhoto;
    }

    /**
     * multipart 요청에서 clubLogoFile Part를 가져온다.
     * 파일이 없거나 크기가 0이면 null 반환.
     */
    private Part getFilePart(HttpServletRequest request) {
        try {
            Part part = request.getPart("clubLogoFile");
            return (part != null && part.getSize() > 0) ? part : null;
        } catch (Exception e) {
            return null;
        }
    }

    // ─────────────────────────────────────────────────────────────────────
    // 파일 저장 / 삭제
    // ─────────────────────────────────────────────────────────────────────

    private String saveClubLogo(HttpServletRequest request, Part part,
                                 int clubNum, int userNum) throws Exception {

        if (part.getSize() > MAX_PHOTO_SIZE) {
            throw new IllegalArgumentException("클럽 로고는 최대 5MB까지 업로드할 수 있습니다.");
        }

        String originalName = getSubmittedFileName(part);

        if (isBlank(originalName)) {
            throw new IllegalArgumentException("업로드 파일명이 올바르지 않습니다.");
        }

        String lower = originalName.toLowerCase();
        String ext;

        if      (lower.endsWith(".jpg"))  ext = ".jpg";
        else if (lower.endsWith(".jpeg")) ext = ".jpeg";
        else if (lower.endsWith(".png"))  ext = ".png";
        else throw new IllegalArgumentException("JPG, JPEG, PNG 파일만 업로드할 수 있습니다.");

        String contentType = part.getContentType();
        if (!"image/jpeg".equals(contentType) && !"image/png".equals(contentType)) {
            throw new IllegalArgumentException("이미지 파일만 업로드할 수 있습니다.");
        }

        String uploadDirPath = request.getServletContext().getRealPath("/uploads/club");
        if (uploadDirPath == null) {
            throw new IllegalArgumentException("업로드 경로를 찾을 수 없습니다.");
        }

        File uploadDir = new File(uploadDirPath);
        if (!uploadDir.exists()) uploadDir.mkdirs();

        String fileName = "club_" + clubNum + "_" + userNum + "_"
                + System.currentTimeMillis() + "_"
                + UUID.randomUUID().toString().replace("-", "").substring(0, 8)
                + ext;

        part.write(new File(uploadDir, fileName).getAbsolutePath());

        return "/uploads/club/" + fileName;
    }

    private void deleteFile(HttpServletRequest request, String path) {
        if (isBlank(path)) return;

        String realPath = request.getServletContext().getRealPath(path);
        if (realPath == null) return;

        File file = new File(realPath);
        if (file.exists() && file.isFile()) {
            file.delete();
        }
    }

    private String getSubmittedFileName(Part part) {
        String header = part.getHeader("content-disposition");
        if (header == null) return null;

        for (String token : header.split(";")) {
            token = token.trim();
            if (token.startsWith("filename")) {
                String name = token.substring(token.indexOf("=") + 1)
                                   .trim().replace("\"", "")
                                   .replace("\\", "/");
                int idx = name.lastIndexOf("/");
                return idx >= 0 ? name.substring(idx + 1) : name;
            }
        }
        return null;
    }

    // ─────────────────────────────────────────────────────────────────────
    // 공통 유틸
    // ─────────────────────────────────────────────────────────────────────

    private String trim(String value) {
        return value == null ? "" : value.trim();
    }

    private boolean isBlank(String value) {
        return value == null || value.trim().isEmpty();
    }

    private int parseInt(String value, int defaultValue) {
        try {
            if (isBlank(value)) return defaultValue;
            return Integer.parseInt(value.trim());
        } catch (NumberFormatException e) {
            return defaultValue;
        }
    }
}