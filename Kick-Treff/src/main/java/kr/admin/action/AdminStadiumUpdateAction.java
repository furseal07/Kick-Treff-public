package kr.admin.action;

import java.io.File;
import java.util.List;
import java.util.UUID;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import jakarta.servlet.http.Part;
import kr.admin.dao.AdminStadiumDAO;
import kr.admin.vo.AdminRefereeVO;
import kr.admin.vo.AdminStadiumVO;
import kr.controller.Action;
import kr.users.vo.UsersVO;
import kr.util.AuthUtil;

public class AdminStadiumUpdateAction implements Action {

    private static final long MAX_PHOTO_SIZE = 5 * 1024 * 1024;

    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {
        request.setCharacterEncoding("UTF-8");

        String authView = checkAdmin(request);
        if (authView != null) return authView;

        long stadiumNum = parseLong(request.getParameter("stadium_num"), 0);
        String reason = trim(request.getParameter("reason"));

        if (stadiumNum <= 0) {
            request.setAttribute("alertMsg", "올바르지 않은 구장 번호입니다.");
            request.setAttribute("redirectUrl", request.getContextPath() + "/adm/stadium/list.do");
            return "common/alert.jsp";
        }

        AdminStadiumDAO dao = AdminStadiumDAO.getInstance();
        AdminStadiumVO before = dao.getStadium(stadiumNum);

        if (before == null) {
            request.setAttribute("alertMsg", "구장 정보를 찾을 수 없습니다.");
            request.setAttribute("redirectUrl", request.getContextPath() + "/adm/stadium/list.do");
            return "common/alert.jsp";
        }

        AdminStadiumVO stadium = buildStadium(request, stadiumNum, before);
        String savedPhotoPath = null;

        try {
            String errorMsg = validate(stadium, reason);

            if (errorMsg != null) {
                return formError(request, dao, stadium, errorMsg);
            }

            String removePhoto = trim(request.getParameter("removePhoto"));
            Part part = getPhotoPart(request);

            if (part != null) {
                savedPhotoPath = saveStadiumPhoto(request, part, stadiumNum);
                stadium.setPhoto(savedPhotoPath);

                if (!isBlank(before.getPhoto()) && before.getPhoto().startsWith("/uploads/stadium/")) {
                    deleteFile(request, before.getPhoto());
                }

            } else if ("Y".equalsIgnoreCase(removePhoto)) {
                if (!isBlank(before.getPhoto()) && before.getPhoto().startsWith("/uploads/stadium/")) {
                    deleteFile(request, before.getPhoto());
                }

                stadium.setPhoto("/uploads/stadium/default-stadium.jpg");

            } else {
                stadium.setPhoto(before.getPhoto());

                if (isBlank(stadium.getPhoto())) {
                    stadium.setPhoto("/uploads/stadium/default-stadium.jpg");
                }
            }

            dao.updateStadium(stadium, reason);

            request.setAttribute("alertMsg", "구장 정보가 수정되었습니다.");
            request.setAttribute("redirectUrl", request.getContextPath() + "/adm/stadium/detail.do?stadium_num=" + stadiumNum);

            return "common/alert.jsp";

        } catch (IllegalArgumentException e) {
            if (savedPhotoPath != null) deleteFile(request, savedPhotoPath);
            return formError(request, dao, stadium, e.getMessage());

        } catch (IllegalStateException e) {
            if (savedPhotoPath != null) deleteFile(request, savedPhotoPath);

            String msg;
            if ("DUPLICATED_STADIUM_NAME".equals(e.getMessage())) {
                msg = "이미 사용 중인 구장명입니다.";
            } else if ("INVALID_REFEREE".equals(e.getMessage())) {
                msg = "활성 상태의 심판 계정을 선택해주세요.";
            } else if ("NOT_FOUND".equals(e.getMessage())) {
                msg = "구장 정보를 찾을 수 없습니다.";
            } else {
                msg = "구장 정보 수정 중 오류가 발생했습니다.";
            }

            return formError(request, dao, stadium, msg);

        } catch (Exception e) {
            if (savedPhotoPath != null) deleteFile(request, savedPhotoPath);
            throw e;
        }
    }

    private String formError(HttpServletRequest request, AdminStadiumDAO dao,
                             AdminStadiumVO stadium, String errorMsg) throws Exception {
        List<AdminRefereeVO> refereeList = dao.getActiveRefereeList();

        request.setAttribute("mode", "update");
        request.setAttribute("formAction", request.getContextPath() + "/adm/stadium/update.do");
        request.setAttribute("stadium", stadium);
        request.setAttribute("refereeList", refereeList);
        request.setAttribute("errorMsg", errorMsg);

        return "adm/stadiumForm.jsp";
    }

    private AdminStadiumVO buildStadium(HttpServletRequest request,
                                        long stadiumNum,
                                        AdminStadiumVO before) {
        AdminStadiumVO stadium = new AdminStadiumVO();

        stadium.setStadiumNum(stadiumNum);
        stadium.setName(trim(request.getParameter("name")));
        stadium.setAddress(trim(request.getParameter("address")));
        stadium.setPhoto(before.getPhoto());
        stadium.setStatus(parseInt(request.getParameter("status"), before.getStatus()));
        stadium.setDescri(trim(request.getParameter("descri")));
        stadium.setPhone(trim(request.getParameter("phone")));
        stadium.setSportType(parseInt(request.getParameter("sportType"), before.getSportType()));
        stadium.setOpenTime(parseInt(request.getParameter("openTime"), before.getOpenTime()));
        stadium.setCloseTime(parseInt(request.getParameter("closeTime"), before.getCloseTime()));
        stadium.setFee(parseInt(request.getParameter("fee"), before.getFee()));
        stadium.setRefUserNum(parseLong(request.getParameter("refUserNum"), before.getRefUserNum()));

        return stadium;
    }

    private String validate(AdminStadiumVO stadium, String reason) {
        if (isBlank(stadium.getName())) {
            return "구장명을 입력하세요.";
        }

        if (stadium.getName().length() < 2 || stadium.getName().length() > 100) {
            return "구장명은 2자 이상 100자 이하로 입력하세요.";
        }

        if (isBlank(stadium.getAddress())) {
            return "구장 주소를 입력하세요.";
        }

        if (stadium.getAddress().length() > 400) {
            return "구장 주소는 최대 400자까지 입력할 수 있습니다.";
        }

        if (isBlank(stadium.getPhone())) {
            return "구장 연락처를 입력하세요.";
        }

        if (!stadium.getPhone().matches("^[0-9\\-]{9,15}$")) {
            return "연락처는 숫자와 하이픈(-)만 사용해 9~15자 이내로 입력하세요.";
        }

        if (stadium.getSportType() != 1 && stadium.getSportType() != 2) {
            return "종목을 선택하세요.";
        }

        if (stadium.getStatus() != 1 && stadium.getStatus() != 2) {
            return "정보 수정 화면에서는 운영 또는 점검 상태만 선택할 수 있습니다. 폐쇄는 상세 화면의 상태 변경 기능을 사용하세요.";
        }

        if (stadium.getOpenTime() < 0 || stadium.getOpenTime() > 24) {
            return "오픈 시간은 0~24 사이로 입력하세요.";
        }

        if (stadium.getCloseTime() < 0 || stadium.getCloseTime() > 24) {
            return "마감 시간은 0~24 사이로 입력하세요.";
        }

        if (stadium.getOpenTime() >= stadium.getCloseTime()) {
            return "마감 시간은 오픈 시간보다 늦어야 합니다.";
        }

        if (stadium.getFee() < 0 || stadium.getFee() > 9999999) {
            return "대관료는 0원 이상 9,999,999원 이하로 입력하세요.";
        }

        if (stadium.getDescri() != null && stadium.getDescri().length() > 4000) {
            return "구장 소개는 최대 4000자까지 입력할 수 있습니다.";
        }

        if (stadium.getRefUserNum() <= 0) {
            return "담당 심판을 선택하세요.";
        }

        if (isBlank(reason)) {
            return "수정 사유를 입력하세요.";
        }

        if (reason.length() > 200) {
            return "수정 사유는 200자 이내로 입력하세요.";
        }

        return null;
    }

    private String checkAdmin(HttpServletRequest request) {
        HttpSession session = request.getSession(false);
        UsersVO loginUser = null;

        if (session != null && session.getAttribute("loginUser") instanceof UsersVO) {
            loginUser = (UsersVO) session.getAttribute("loginUser");
        }

        if (loginUser == null) {
            return AuthUtil.loginRequired(request);
        }

        if (loginUser.getRole() != 9) {
            request.setAttribute("alertMsg", "관리자만 접근할 수 있습니다.");
            request.setAttribute("redirectUrl", request.getContextPath() + "/main/main.do");
            return "common/alert.jsp";
        }

        return null;
    }

    private Part getPhotoPart(HttpServletRequest request) {
        try {
            Part part = request.getPart("stadiumPhotoFile");
            return part != null && part.getSize() > 0 ? part : null;
        } catch (Exception e) {
            return null;
        }
    }

    private String saveStadiumPhoto(HttpServletRequest request, Part part, long stadiumNum) throws Exception {
        if (part.getSize() > MAX_PHOTO_SIZE) {
            throw new IllegalArgumentException("구장 이미지는 최대 5MB까지 업로드할 수 있습니다.");
        }

        String originalName = getSubmittedFileName(part);

        if (isBlank(originalName)) {
            throw new IllegalArgumentException("업로드 파일명이 올바르지 않습니다.");
        }

        String lower = originalName.toLowerCase();
        String ext;

        if (lower.endsWith(".jpg")) {
            ext = ".jpg";
        } else if (lower.endsWith(".jpeg")) {
            ext = ".jpeg";
        } else if (lower.endsWith(".png")) {
            ext = ".png";
        } else {
            throw new IllegalArgumentException("JPG, JPEG, PNG 파일만 업로드할 수 있습니다.");
        }

        String contentType = part.getContentType();

        if (!"image/jpeg".equals(contentType) && !"image/png".equals(contentType)) {
            throw new IllegalArgumentException("이미지 파일만 업로드할 수 있습니다.");
        }

        String uploadDirPath = request.getServletContext().getRealPath("/uploads/stadium");

        if (uploadDirPath == null) {
            throw new IllegalArgumentException("업로드 경로를 찾을 수 없습니다.");
        }

        File uploadDir = new File(uploadDirPath);
        if (!uploadDir.exists()) uploadDir.mkdirs();

        String fileName = "stadium_" + stadiumNum + "_"
                + System.currentTimeMillis() + "_"
                + UUID.randomUUID().toString().replace("-", "").substring(0, 8)
                + ext;

        part.write(new File(uploadDir, fileName).getAbsolutePath());

        return "/uploads/stadium/" + fileName;
    }

    private String getSubmittedFileName(Part part) {
        String header = part.getHeader("content-disposition");
        if (header == null) return null;

        for (String token : header.split(";")) {
            token = token.trim();

            if (token.startsWith("filename")) {
                String name = token.substring(token.indexOf("=") + 1)
                        .trim()
                        .replace("\"", "")
                        .replace("\\", "/");

                int idx = name.lastIndexOf("/");
                return idx >= 0 ? name.substring(idx + 1) : name;
            }
        }

        return null;
    }

    private void deleteFile(HttpServletRequest request, String path) {
        if (isBlank(path)) return;
        if (!path.startsWith("/uploads/stadium/")) return;

        String realPath = request.getServletContext().getRealPath(path);
        if (realPath == null) return;

        File file = new File(realPath);

        if (file.exists() && file.isFile()) {
            file.delete();
        }
    }

    private String trim(String value) {
        return value == null ? "" : value.trim();
    }

    private boolean isBlank(String value) {
        return value == null || value.trim().length() == 0;
    }

    private int parseInt(String value, int defaultValue) {
        try {
            if (isBlank(value)) return defaultValue;
            return Integer.parseInt(value.trim());
        } catch (Exception e) {
            return defaultValue;
        }
    }

    private long parseLong(String value, long defaultValue) {
        try {
            if (isBlank(value)) return defaultValue;
            return Long.parseLong(value.trim());
        } catch (Exception e) {
            return defaultValue;
        }
    }
}