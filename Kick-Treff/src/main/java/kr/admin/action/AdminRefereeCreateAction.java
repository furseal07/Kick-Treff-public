package kr.admin.action;

import java.sql.Date;

import org.mindrot.jbcrypt.BCrypt;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import kr.admin.dao.AdminRefereeAccountDAO;
import kr.admin.vo.AdminRefereeAccountVO;
import kr.controller.Action;
import kr.users.vo.UsersVO;
import kr.util.AuthUtil;

public class AdminRefereeCreateAction implements Action {

    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {
        request.setCharacterEncoding("UTF-8");

        String authView = checkAdmin(request);
        if (authView != null) return authView;

        AdminRefereeAccountDAO dao = AdminRefereeAccountDAO.getInstance();

        String rawPassword = trim(request.getParameter("initialPassword"));
        long stadiumNum = parseLong(request.getParameter("stadiumNum"), 0);

        AdminRefereeAccountVO referee = buildReferee(request, rawPassword);

        String errorMsg = validate(referee, rawPassword);

        if (errorMsg != null) {
            return formError(request, dao, referee, stadiumNum, errorMsg);
        }

        try {
            referee.setPasswd(BCrypt.hashpw(rawPassword, BCrypt.gensalt()));

            long createdUserNum = dao.insertReferee(referee, stadiumNum);

            AdminRefereeAccountVO blank = new AdminRefereeAccountVO();
            blank.setGender(1);
            blank.setBirthDate(Date.valueOf("1990-01-01"));
            blank.setZipcode("00000");
            blank.setAddressBasic("관리자 생성 심판 계정");
            blank.setAddressDetail("심판 경력 0년");
            blank.setProfileImage("/uploads/profile/default-ref.png");

            request.setAttribute("referee", blank);
            request.setAttribute("stadiumOptions", dao.getStadiumOptions());
            request.setAttribute("selectedStadiumNum", 0);

            request.setAttribute("createdUserNum", createdUserNum);
            request.setAttribute("createdLoginId", referee.getLoginId());
            request.setAttribute("createdNickname", referee.getNickname());
            request.setAttribute("createdInitialPassword", rawPassword);

            return "adm/refereeCreateForm.jsp";

        } catch (IllegalStateException e) {
            if ("DUPLICATED_LOGIN_ID".equals(e.getMessage())) {
                errorMsg = "이미 사용 중인 아이디입니다.";
            } else if ("DUPLICATED_NICKNAME".equals(e.getMessage())) {
                errorMsg = "이미 사용 중인 닉네임입니다.";
            } else if ("DUPLICATED_EMAIL".equals(e.getMessage())) {
                errorMsg = "이미 사용 중인 이메일입니다.";
            } else {
                errorMsg = "심판 계정 생성 중 오류가 발생했습니다.";
            }

            return formError(request, dao, referee, stadiumNum, errorMsg);
        }
    }

    private AdminRefereeAccountVO buildReferee(HttpServletRequest request, String rawPassword) {
        AdminRefereeAccountVO referee = new AdminRefereeAccountVO();

        referee.setLoginId(trim(request.getParameter("loginId")));
        referee.setName(trim(request.getParameter("name")));
        referee.setNickname(trim(request.getParameter("nickname")));
        referee.setEmail(trim(request.getParameter("email")));
        referee.setPhone(trim(request.getParameter("phone")));
        referee.setGender(parseInt(request.getParameter("gender"), 1));
        referee.setBirthDate(parseDate(request.getParameter("birthDate"), "1990-01-01"));
        referee.setZipcode(defaultValue(trim(request.getParameter("zipcode")), "00000"));
        referee.setAddressBasic(defaultValue(trim(request.getParameter("addressBasic")), "관리자 생성 심판 계정"));

        int careerYears = parseInt(request.getParameter("careerYears"), 0);
        referee.setAddressDetail("심판 경력 " + careerYears + "년");

        referee.setProfileImage("/uploads/profile/default-ref.png");
        referee.setStatus(1);
        referee.setPasswd(rawPassword);

        return referee;
    }

    private String validate(AdminRefereeAccountVO referee, String rawPassword) {
        if (isBlank(referee.getLoginId())) {
            return "아이디를 입력하세요.";
        }

        if (!referee.getLoginId().matches("^[A-Za-z0-9_]{4,20}$")) {
            return "아이디는 영문, 숫자, 언더바 조합 4~20자로 입력하세요.";
        }

        if (isBlank(rawPassword)) {
            return "초기 비밀번호를 입력하세요.";
        }

        if (!isValidPassword(rawPassword)) {
            return "초기 비밀번호는 8자 이상, 영문+숫자+특수문자 조합이어야 합니다.";
        }

        if (isBlank(referee.getName())) {
            return "이름을 입력하세요.";
        }

        if (referee.getName().length() > 50) {
            return "이름은 50자 이내로 입력하세요.";
        }

        if (isBlank(referee.getNickname())) {
            return "닉네임을 입력하세요.";
        }

        if (referee.getNickname().length() < 2 || referee.getNickname().length() > 30) {
            return "닉네임은 2자 이상 30자 이하로 입력하세요.";
        }

        if (isBlank(referee.getEmail())) {
            return "이메일을 입력하세요.";
        }

        if (!referee.getEmail().matches("^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$")) {
            return "이메일 형식이 올바르지 않습니다.";
        }

        if (isBlank(referee.getPhone())) {
            return "전화번호를 입력하세요.";
        }

        if (!referee.getPhone().matches("^[0-9\\-]{9,15}$")) {
            return "전화번호는 숫자와 하이픈(-)만 사용해 9~15자로 입력하세요.";
        }

        if (referee.getGender() != 1 && referee.getGender() != 2) {
            return "성별 값을 확인하세요.";
        }

        return null;
    }

    private boolean isValidPassword(String password) {
        if (password == null || password.length() < 8) return false;

        boolean hasLetter = password.matches(".*[A-Za-z].*");
        boolean hasDigit = password.matches(".*[0-9].*");
        boolean hasSpecial = password.matches(".*[^A-Za-z0-9].*");

        return hasLetter && hasDigit && hasSpecial;
    }

    private String formError(HttpServletRequest request, AdminRefereeAccountDAO dao,
                             AdminRefereeAccountVO referee, long stadiumNum,
                             String errorMsg) throws Exception {
        request.setAttribute("referee", referee);
        request.setAttribute("stadiumOptions", dao.getStadiumOptions());
        request.setAttribute("selectedStadiumNum", stadiumNum);
        request.setAttribute("errorMsg", errorMsg);

        return "adm/refereeCreateForm.jsp";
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

    private String trim(String value) {
        return value == null ? "" : value.trim();
    }

    private String defaultValue(String value, String defaultValue) {
        return isBlank(value) ? defaultValue : value;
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

    private Date parseDate(String value, String defaultValue) {
        try {
            if (isBlank(value)) return Date.valueOf(defaultValue);
            return Date.valueOf(value.trim());
        } catch (Exception e) {
            return Date.valueOf(defaultValue);
        }
    }
}