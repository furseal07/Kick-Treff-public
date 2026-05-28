package kr.team.action;

import java.io.File;
import java.util.UUID;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import jakarta.servlet.http.Part;

import kr.controller.Action;
import kr.team.dao.ClubDAO;
import kr.team.vo.ClubVO;
import kr.util.AuthUtil;

public class ClubCreateAction implements Action {

    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {

        request.setCharacterEncoding("UTF-8");
        
        if (!AuthUtil.isLogin(request)) {
            return AuthUtil.loginRequired(request);
        }

        int userNum = AuthUtil.getLoginUserNum(request);

        if (userNum <= 0) {
            request.setAttribute("errorMsg", "로그인 후 클럽을 생성할 수 있습니다.");
            return "user/team/createForm.jsp";
        }

        String name = trim(request.getParameter("name"));
        String sido = trim(request.getParameter("sido"));
        String sigungu = trim(request.getParameter("sigungu"));

        String region = "";

        if (sido.length() > 0 && sigungu.length() > 0) {
            region = sido + " " + sigungu;
        } else {
            region = trim(request.getParameter("region"));
        }
        String descri = trim(request.getParameter("descri"));
        String maxNumberParam = trim(request.getParameter("max_number"));

        int maxNumber = parseInt(maxNumberParam, 0);

        ClubVO club = new ClubVO();
        club.setUserNum(userNum);
        club.setName(name);
        club.setRegion(region);
        club.setDescri(descri);
        club.setMaxNumber(maxNumber);
        club.setPhoto(null);

        // clubs.status: 1=모집중, 2=모집마감, 3=해체
        club.setStatus(1);

        request.setAttribute("club", club);

        String errorMsg = validateClub(club);

        if (errorMsg != null) {
            request.setAttribute("errorMsg", errorMsg);
            return "user/team/createForm.jsp";
        }

        ClubDAO dao = ClubDAO.getInstance();

        Part logoPart = request.getPart("clubLogoFile");
        String savedLogoPath = null;

        try {
            if (logoPart != null && logoPart.getSize() > 0) {
                savedLogoPath = saveClubLogo(request, logoPart, userNum);
                club.setPhoto(savedLogoPath);
            }

            int clubNum = dao.insertClub(club);

            /*
             * 클럽 생성자는 clubs_member.role = 2, 즉 팀장.
             * 생성 직후 사용자 사이드바가 LDR 메뉴를 보여주도록 세션을 즉시 갱신한다.
             */
            HttpSession session = request.getSession(false);

            if (session != null) {
                session.setAttribute("myClubNum", clubNum);
                session.setAttribute("clubRole", 2);
                session.setAttribute("isClubLeader", Boolean.TRUE);
            }

            /*
             * 대시보드 내부 흐름을 유지하려면 /user/team/detail.do 추천.
             * 공개 상세로 보내면 대시보드 사이드바가 안 보일 수 있음.
             */
            return "redirect:/user/team/detail.do?club_num=" + clubNum;

            /*
             * 팀 상세 페이지가 아직 없으면 임시로 아래 사용 가능.
             * return "redirect:/user/team/createForm.do?created=1&clubNum=" + clubNum;
             */

        } catch (IllegalArgumentException e) {
            if (savedLogoPath != null) {
                deleteClubLogoFile(request, savedLogoPath);
            }

            request.setAttribute("errorMsg", e.getMessage());
            request.setAttribute("club", club);
            return "user/team/createForm.jsp";

        } catch (IllegalStateException e) {
            if (savedLogoPath != null) {
                deleteClubLogoFile(request, savedLogoPath);
            }

            if ("ALREADY_HAS_CLUB".equals(e.getMessage())) {
                request.setAttribute("errorMsg", "이미 소속된 팀이 있습니다. 기존 팀에서 탈퇴 후 생성 가능합니다.");
            } else if ("DUPLICATED_CLUB_NAME".equals(e.getMessage())) {
                request.setAttribute("errorMsg", "이미 사용 중인 클럽명입니다.");
            } else {
                request.setAttribute("errorMsg", "클럽 생성 중 오류가 발생했습니다.");
            }

            request.setAttribute("club", club);
            return "user/team/createForm.jsp";

        } catch (Exception e) {
            if (savedLogoPath != null) {
                deleteClubLogoFile(request, savedLogoPath);
            }

            throw e;
        }
    }

    private String validateClub(ClubVO club) {
        if (isBlank(club.getName())) {
            return "클럽명을 입력하세요.";
        }

        if (club.getName().length() < 2 || club.getName().length() > 50) {
            return "클럽명은 2자 이상 50자 이하로 입력하세요.";
        }

        if (!club.getName().matches("^[가-힣a-zA-Z0-9 _-]+$")) {
            return "클럽명은 한글, 영문, 숫자, 공백, -, _ 만 사용할 수 있습니다.";
        }

        if (isBlank(club.getRegion())) {
            return "활동 지역을 선택하세요.";
        }

        if (isBlank(club.getDescri())) {
            return "클럽 소개를 입력하세요.";
        }

        if (club.getDescri().length() > 4000) {
            return "클럽 소개는 최대 4000자까지 입력할 수 있습니다.";
        }

        if (club.getMaxNumber() <= 0) {
            return "인원 제한을 선택하세요.";
        }

        if (club.getMaxNumber() < 2 || club.getMaxNumber() > 99) {
            return "인원 제한은 2명 이상 99명 이하로 선택하세요.";
        }

        if (club.getPhoto() != null && club.getPhoto().length() > 400) {
            return "로고 이미지 URL은 최대 400자까지 입력할 수 있습니다.";
        }

        return null;
    }

    private String trim(String value) {
        return value == null ? "" : value.trim();
    }

    private int parseInt(String value, int defaultValue) {
        try {
            if (value == null || value.trim().length() == 0) {
                return defaultValue;
            }

            return Integer.parseInt(value.trim());

        } catch (NumberFormatException e) {
            return defaultValue;
        }
    }

    private boolean isBlank(String value) {
        return value == null || value.trim().length() == 0;
    }
    
    private String saveClubLogo(HttpServletRequest request, Part part, int userNum) throws Exception {
        long maxSize = 5 * 1024 * 1024;

        if (part.getSize() > maxSize) {
            throw new IllegalArgumentException("클럽 로고는 최대 5MB까지 업로드할 수 있습니다.");
        }

        String submittedFileName = getSubmittedFileName(part);

        if (submittedFileName == null || submittedFileName.length() == 0) {
            throw new IllegalArgumentException("업로드 파일명이 올바르지 않습니다.");
        }

        String lowerName = submittedFileName.toLowerCase();
        String ext;

        if (lowerName.endsWith(".jpg")) {
            ext = ".jpg";
        } else if (lowerName.endsWith(".jpeg")) {
            ext = ".jpeg";
        } else if (lowerName.endsWith(".png")) {
            ext = ".png";
        } else {
            throw new IllegalArgumentException("JPG, JPEG, PNG 파일만 업로드할 수 있습니다.");
        }

        String contentType = part.getContentType();

        if (!"image/jpeg".equals(contentType) && !"image/png".equals(contentType)) {
            throw new IllegalArgumentException("이미지 파일만 업로드할 수 있습니다.");
        }

        String uploadDirPath = request.getServletContext().getRealPath("/uploads/club");

        if (uploadDirPath == null) {
            throw new IllegalArgumentException("업로드 경로를 찾을 수 없습니다.");
        }

        File uploadDir = new File(uploadDirPath);

        if (!uploadDir.exists()) {
            uploadDir.mkdirs();
        }

        String fileName =
            "club_" +
            userNum +
            "_" +
            System.currentTimeMillis() +
            "_" +
            UUID.randomUUID().toString().replace("-", "").substring(0, 8) +
            ext;

        File saveFile = new File(uploadDir, fileName);

        part.write(saveFile.getAbsolutePath());

        return "/uploads/club/" + fileName;
    }

    private String getSubmittedFileName(Part part) {
        String header = part.getHeader("content-disposition");

        if (header == null) {
            return null;
        }

        String[] tokens = header.split(";");

        for (String token : tokens) {
            token = token.trim();

            if (token.startsWith("filename")) {
                String fileName = token.substring(token.indexOf("=") + 1).trim().replace("\"", "");

                fileName = fileName.replace("\\", "/");

                int slashIndex = fileName.lastIndexOf("/");

                if (slashIndex >= 0) {
                    fileName = fileName.substring(slashIndex + 1);
                }

                return fileName;
            }
        }

        return null;
    }

    private void deleteClubLogoFile(HttpServletRequest request, String logoPath) {
        if (logoPath == null || logoPath.trim().length() == 0) {
            return;
        }

        if (!logoPath.startsWith("/uploads/club/")) {
            return;
        }

        String realPath = request.getServletContext().getRealPath(logoPath);

        if (realPath == null) {
            return;
        }

        File file = new File(realPath);

        if (file.exists() && file.isFile()) {
            file.delete();
        }
    }
}