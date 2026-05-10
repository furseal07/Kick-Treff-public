package kr.users.action;

import java.util.LinkedHashSet;
import java.util.Set;
import java.io.File;
import java.util.UUID;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import jakarta.servlet.http.Part;

import kr.controller.Action;
import kr.users.dao.MyPageUpdateDAO;
import kr.users.vo.MyPageUpdateVO;
import kr.users.vo.UsersVO;
import kr.util.AuthUtil;

/**
 * 프로필 수정 처리
 * URL: /user/mypage/update.do
 */
public class MyPageUpdateAction implements Action {

    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {
        request.setCharacterEncoding("UTF-8");

        if (!AuthUtil.isLogin(request)) {
            return AuthUtil.loginRequired(request);
        }

        int userNum = AuthUtil.getLoginUserNum(request);

        if (userNum <= 0) {
            return AuthUtil.loginRequired(request);
        }

        MyPageUpdateDAO dao = MyPageUpdateDAO.getInstance();
        MyPageUpdateVO profile = dao.getProfileForUpdate(userNum);

        if (profile == null) {
            request.setAttribute("alertMsg", "회원 정보를 찾을 수 없습니다. 다시 로그인해주세요.");
            request.setAttribute("redirectUrl", request.getContextPath() + "/users/loginUserForm.do");
            return "common/alert.jsp";
        }

        // 기존 조회값에 수정 입력값을 덮어쓴다. 서버 검증 실패 시 폼에 다시 출력하기 위함.
        profile.setNickname(trim(request.getParameter("nickname")));
        profile.setEmail(trim(request.getParameter("email")));
        profile.setPhone(formatPhone(trim(request.getParameter("phone"))));
        profile.setZipcode(trim(request.getParameter("zipcode")));
        profile.setAddressBasic(trim(request.getParameter("addressBasic")));
        profile.setAddressDetail(trim(request.getParameter("addressDetail")));
        
        String oldProfileImage = profile.getProfileImage();
        profile.setProfileImage(oldProfileImage);
        
        profile.setMainPosition(parseInt(request.getParameter("mainPosition"), 0));
        profile.setSubPositions(parseSubPositions(request.getParameter("subPositions"), profile.getMainPosition()));

        String errorMsg = validate(profile);

        if (errorMsg != null) {
            request.setAttribute("errorMsg", errorMsg);
            request.setAttribute("profile", profile);
            return "users/myPageUpdateForm.jsp";
        }

        String deleteProfileImage = request.getParameter("deleteProfileImage");
        Part profileImagePart = request.getPart("profileImageFile");
        String savedProfileImage = null;

        try {
            /*
             * 1. 새 파일을 선택한 경우
             *    → 서버에 저장하고 DB에는 경로만 저장
             */
            if (profileImagePart != null && profileImagePart.getSize() > 0) {
                savedProfileImage = saveProfileImage(request, profileImagePart, userNum);
                profile.setProfileImage(savedProfileImage);
            }

            /*
             * 2. 새 파일은 없고 "기본 이미지 사용"을 선택한 경우
             *    → DB profile_image를 null로 변경
             */
            else if ("Y".equals(deleteProfileImage)) {
                profile.setProfileImage(null);
            }

            /*
             * 3. 새 파일도 없고 삭제도 아니면
             *    → 기존 이미지 유지
             */

            dao.updateProfile(profile);

            /*
             * DB 업데이트 성공 후 기존 파일 삭제
             */
            if (savedProfileImage != null) {
                deleteProfileImageFile(request, oldProfileImage);
            } else if ("Y".equals(deleteProfileImage)) {
                deleteProfileImageFile(request, oldProfileImage);
            }

        } catch (IllegalArgumentException e) {
            /*
             * 파일 형식/용량 오류
             */
            if (savedProfileImage != null) {
                deleteProfileImageFile(request, savedProfileImage);
            }

            profile.setProfileImage(oldProfileImage);
            request.setAttribute("errorMsg", e.getMessage());
            request.setAttribute("profile", profile);
            return "users/myPageUpdateForm.jsp";

        } catch (IllegalStateException e) {
            /*
             * 닉네임/이메일 중복 등 DAO 검증 오류
             */
            if (savedProfileImage != null) {
                deleteProfileImageFile(request, savedProfileImage);
            }

            profile.setProfileImage(oldProfileImage);

            if ("DUPLICATED_NICKNAME".equals(e.getMessage())) {
                request.setAttribute("errorMsg", "이미 사용 중인 닉네임입니다.");
            } else if ("DUPLICATED_EMAIL".equals(e.getMessage())) {
                request.setAttribute("errorMsg", "이미 사용 중인 이메일입니다.");
            } else if ("USER_NOT_FOUND".equals(e.getMessage())) {
                request.setAttribute("errorMsg", "회원 정보를 찾을 수 없습니다.");
            } else {
                request.setAttribute("errorMsg", "프로필 수정 중 오류가 발생했습니다.");
            }

            request.setAttribute("profile", profile);
            return "users/myPageUpdateForm.jsp";

        } catch (Exception e) {
            /*
             * DB 오류 등 예외 발생 시 새로 저장된 파일 삭제
             */
            if (savedProfileImage != null) {
                deleteProfileImageFile(request, savedProfileImage);
            }

            throw e;
        }

        updateSessionUser(request, profile);

        return "redirect:/user/mypage.do?updated=1";
    }

    private void updateSessionUser(HttpServletRequest request, MyPageUpdateVO profile) {
        HttpSession session = request.getSession(false);

        if (session == null) {
            return;
        }

        Object loginUser = session.getAttribute("loginUser");

        if (loginUser instanceof UsersVO) {
            UsersVO user = (UsersVO) loginUser;
            user.setEmail(profile.getEmail());
            user.setProfile_image(profile.getProfileImage());
            session.setAttribute("loginUser", user);
        }
    }

    private String validate(MyPageUpdateVO profile) {
        if (profile.getNickname() == null || profile.getNickname().length() == 0) {
            return "닉네임을 입력하세요.";
        }

        if (!profile.getNickname().matches("^[가-힣a-zA-Z0-9]{2,20}$")) {
            return "닉네임은 한글, 영문, 숫자 2~20자로 입력하세요.";
        }

        if (profile.getEmail() == null || profile.getEmail().length() == 0) {
            return "이메일을 입력하세요.";
        }

        if (!profile.getEmail().matches("^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$")) {
            return "이메일 형식이 올바르지 않습니다.";
        }

        if (profile.getPhone() == null || profile.getPhone().length() == 0) {
            return "전화번호를 입력하세요.";
        }

        if (!profile.getPhone().matches("^010-\\d{4}-\\d{4}$")) {
            return "전화번호는 010-0000-0000 형식으로 입력하세요.";
        }

        if (profile.getZipcode() == null || !profile.getZipcode().matches("^\\d{5}$")) {
            return "우편번호는 숫자 5자리로 입력하세요.";
        }

        if (profile.getAddressBasic() == null || profile.getAddressBasic().trim().length() == 0) {
            return "기본 주소를 입력하세요.";
        }

        if (profile.getAddressBasic().length() > 200) {
            return "기본 주소는 200자 이하로 입력하세요.";
        }

        if (profile.getAddressDetail() != null && profile.getAddressDetail().length() > 400) {
            return "상세 주소는 400자 이하로 입력하세요.";
        }

        if (profile.getProfileImage() != null && profile.getProfileImage().length() > 400) {
            return "프로필 이미지 경로는 400자 이하로 입력하세요.";
        }

        if (profile.getMainPosition() < 1 || profile.getMainPosition() > 4) {
            return "주 포지션을 선택하세요.";
        }

        int[] subPositions = profile.getSubPositions();

        if (subPositions != null && subPositions.length > 3) {
            return "부 포지션은 최대 3개까지 선택할 수 있습니다.";
        }

        if (subPositions != null) {
            for (int sub : subPositions) {
                if (sub < 1 || sub > 4) {
                    return "부 포지션 값이 올바르지 않습니다.";
                }

                if (sub == profile.getMainPosition()) {
                    return "주 포지션과 부 포지션은 중복 선택할 수 없습니다.";
                }
            }
        }

        return null;
    }

    private int[] parseSubPositions(String value, int mainPosition) {
        if (value == null || value.trim().length() == 0) {
            return new int[0];
        }

        String[] tokens = value.split(",");
        Set<Integer> set = new LinkedHashSet<Integer>();

        for (String token : tokens) {
            int pos = parseInt(token, 0);

            if (pos >= 1 && pos <= 4 && pos != mainPosition) {
                set.add(Integer.valueOf(pos));
            }
        }

        int limit = Math.min(set.size(), 3);
        int[] result = new int[limit];
        int index = 0;

        for (Integer pos : set) {
            if (index >= limit) {
                break;
            }

            result[index++] = pos.intValue();
        }

        return result;
    }

    private String formatPhone(String value) {
        if (value == null) {
            return "";
        }

        String onlyNumber = value.replaceAll("[^0-9]", "");

        if (onlyNumber.length() == 11) {
            return onlyNumber.substring(0, 3) + "-" + onlyNumber.substring(3, 7) + "-" + onlyNumber.substring(7);
        }

        return value.trim();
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

    private String trim(String value) {
        return value == null ? "" : value.trim();
    }
    
    private String saveProfileImage(HttpServletRequest request, Part part, int userNum) throws Exception {
        long maxSize = 5 * 1024 * 1024;

        if (part.getSize() > maxSize) {
            throw new IllegalArgumentException("프로필 이미지는 최대 5MB까지 업로드할 수 있습니다.");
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

        String uploadDirPath = request.getServletContext().getRealPath("/uploads/profile");

        if (uploadDirPath == null) {
            throw new IllegalArgumentException("업로드 경로를 찾을 수 없습니다.");
        }

        File uploadDir = new File(uploadDirPath);

        if (!uploadDir.exists()) {
            uploadDir.mkdirs();
        }

        String fileName =
            "profile_" +
            userNum +
            "_" +
            System.currentTimeMillis() +
            "_" +
            UUID.randomUUID().toString().replace("-", "").substring(0, 8) +
            ext;

        File saveFile = new File(uploadDir, fileName);

        part.write(saveFile.getAbsolutePath());

        /*
         * DB에는 파일 자체가 아니라 경로만 저장한다.
         */
        return "/uploads/profile/" + fileName;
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

    private void deleteProfileImageFile(HttpServletRequest request, String profileImage) {
        if (profileImage == null || profileImage.trim().length() == 0) {
            return;
        }

        /*
         * 기본 이미지, 외부 URL, 직접 경로가 아닌 값은 삭제하지 않는다.
         */
        if (!profileImage.startsWith("/uploads/profile/")) {
            return;
        }

        String realPath = request.getServletContext().getRealPath(profileImage);

        if (realPath == null) {
            return;
        }

        File file = new File(realPath);

        if (file.exists() && file.isFile()) {
            file.delete();
        }
    }
}
