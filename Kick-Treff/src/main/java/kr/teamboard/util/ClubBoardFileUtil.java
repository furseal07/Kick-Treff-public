package kr.teamboard.util;

import java.io.File;
import java.io.IOException;
import java.util.UUID;

import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.Part;

/**
 * 클럽 게시판 전용 파일 업로드 유틸
 *
 * 기존 kr.util.FileUtil은 건드리지 않고,
 * 팀 게시판 이미지 첨부만 이 유틸에서 처리한다.
 *
 * 저장 방식:
 * - 실제 저장 위치: webapp/upload/team-board/
 * - DB 저장 값: team-board/저장파일명
 *
 * 예:
 * - 실제 파일: /upload/team-board/uuid.png
 * - DB 값: team-board/uuid.png
 *
 * JSP 출력 예:
 * <img src="${pageContext.request.contextPath}/upload/${board.image1}">
 */
public final class ClubBoardFileUtil {

    private static final String UPLOAD_ROOT = "/upload";
    private static final String TEAM_BOARD_DIR = "team-board";

    public static final long MAX_IMAGE_SIZE = 5L * 1024 * 1024; // 5MB
    public static final int MAX_IMAGE_COUNT = 3;

    private static final String[] IMAGE_PARAM_NAMES = {
        "image1", "image2", "image3"
    };

    private ClubBoardFileUtil() {}

    /**
     * 게시글 이미지 최대 3장 업로드.
     *
     * form input name:
     * - image1
     * - image2
     * - image3
     *
     * 반환:
     * - result[0] = image1 DB 저장값
     * - result[1] = image2 DB 저장값
     * - result[2] = image3 DB 저장값
     *
     * 업로드하지 않은 칸은 null.
     */
    public static String[] uploadBoardImages(HttpServletRequest request)
            throws IOException, ServletException {

        String[] storedImages = new String[MAX_IMAGE_COUNT];

        for (int i = 0; i < IMAGE_PARAM_NAMES.length; i++) {
            Part part = request.getPart(IMAGE_PARAM_NAMES[i]);

            if (isEmptyPart(part)) {
                storedImages[i] = null;
                continue;
            }

            validateImagePart(part);

            storedImages[i] = saveImage(request, part);
        }

        return storedImages;
    }

    /**
     * 수정 화면에서 이미지 유지/교체 처리용.
     *
     * 규칙:
     * - 새 이미지가 있으면 새 이미지 사용
     * - 새 이미지가 없으면 기존 이미지 유지
     */
    public static String[] mergeImages(String[] oldImages, String[] newImages) {
        String[] result = new String[MAX_IMAGE_COUNT];

        for (int i = 0; i < MAX_IMAGE_COUNT; i++) {
            String oldImage = getArrayValue(oldImages, i);
            String newImage = getArrayValue(newImages, i);

            if (hasText(newImage)) {
                result[i] = newImage;
            } else {
                result[i] = oldImage;
            }
        }

        return result;
    }

    /**
     * 수정 시 교체된 기존 이미지만 삭제.
     *
     * 예:
     * oldImages[0] = team-board/a.png
     * newImages[0] = team-board/b.png
     * finalImages[0] = team-board/b.png
     *
     * 이 경우 a.png 삭제.
     */
    public static void removeReplacedImages(
            HttpServletRequest request,
            String[] oldImages,
            String[] finalImages) {

        for (int i = 0; i < MAX_IMAGE_COUNT; i++) {
            String oldImage = getArrayValue(oldImages, i);
            String finalImage = getArrayValue(finalImages, i);

            if (hasText(oldImage) && !oldImage.equals(finalImage)) {
                removeImage(request, oldImage);
            }
        }
    }

    /**
     * 게시글 삭제 시 첨부 이미지 전체 삭제.
     */
    public static void removeBoardImages(
            HttpServletRequest request,
            String image1,
            String image2,
            String image3) {

        removeImage(request, image1);
        removeImage(request, image2);
        removeImage(request, image3);
    }

    /**
     * 배열 기반 이미지 삭제.
     */
    public static void removeBoardImages(
            HttpServletRequest request,
            String[] images) {

        if (images == null) {
            return;
        }

        for (String image : images) {
            removeImage(request, image);
        }
    }

    /**
     * 단일 이미지 삭제.
     *
     * DB 저장값 기준:
     * - team-board/uuid.png
     */
    public static void removeImage(
            HttpServletRequest request,
            String storedPath) {

        if (!hasText(storedPath)) {
            return;
        }

        String safePath = normalizeStoredPath(storedPath);

        if (!hasText(safePath)) {
            return;
        }

        try {
            File uploadRoot = getUploadRootDirectory(request);
            File targetFile = new File(uploadRoot, safePath);

            String rootPath = uploadRoot.getCanonicalPath();
            String targetPath = targetFile.getCanonicalPath();

            // 경로 조작 방지
            if (!targetPath.startsWith(rootPath)) {
                return;
            }

            if (targetFile.exists() && targetFile.isFile()) {
                targetFile.delete();
            }

        } catch (Exception e) {
            // 파일 삭제 실패가 게시글 삭제 실패로 이어지지 않도록 무시
        }
    }

    /**
     * 이미지 저장.
     *
     * 반환값은 DB에 저장할 상대 경로:
     * team-board/uuid.png
     */
    private static String saveImage(
            HttpServletRequest request,
            Part part)
            throws IOException {

        String originalName = getSubmittedFileName(part);
        String extension = getExtension(originalName);
        String savedName = UUID.randomUUID().toString() + "." + extension;

        File uploadDir = getTeamBoardUploadDirectory(request);
        File saveFile = new File(uploadDir, savedName);

        part.write(saveFile.getAbsolutePath());

        return TEAM_BOARD_DIR + "/" + savedName;
    }

    /**
     * 업로드 이미지 검증.
     *
     * 조건:
     * - jpg/jpeg/png 확장자만 허용
     * - image/jpeg 또는 image/png MIME 타입만 허용
     * - 파일당 최대 5MB
     */
    private static void validateImagePart(Part part) {
        String filename = getSubmittedFileName(part);

        if (!hasText(filename)) {
            return;
        }

        if (part.getSize() > MAX_IMAGE_SIZE) {
            throw new IllegalArgumentException("이미지는 파일당 최대 5MB까지 업로드할 수 있습니다.");
        }

        String extension = getExtension(filename);

        if (!isAllowedImageExtension(extension)) {
            throw new IllegalArgumentException("이미지는 jpg, jpeg, png 형식만 업로드할 수 있습니다.");
        }

        String contentType = part.getContentType();

        if (contentType == null) {
            throw new IllegalArgumentException("이미지 파일만 업로드할 수 있습니다.");
        }

        if (!"image/jpeg".equalsIgnoreCase(contentType)
                && !"image/png".equalsIgnoreCase(contentType)) {
            throw new IllegalArgumentException("이미지 파일만 업로드할 수 있습니다.");
        }
    }

    /**
     * Part 비어있는지 확인.
     */
    private static boolean isEmptyPart(Part part) {
        if (part == null) {
            return true;
        }

        String filename = getSubmittedFileName(part);

        return !hasText(filename) || part.getSize() <= 0;
    }

    /**
     * 업로드 루트 디렉토리.
     *
     * 기본:
     * - webapp/upload
     *
     * getRealPath가 null인 환경이면:
     * - user.home/kick-treff-upload
     */
    private static File getUploadRootDirectory(HttpServletRequest request) {
        String realPath = request.getServletContext().getRealPath(UPLOAD_ROOT);

        File uploadRoot;

        if (hasText(realPath)) {
            uploadRoot = new File(realPath);
        } else {
            uploadRoot = new File(
                    System.getProperty("user.home"),
                    "kick-treff-upload");
        }

        if (!uploadRoot.exists()) {
            uploadRoot.mkdirs();
        }

        return uploadRoot;
    }

    /**
     * 팀 게시판 이미지 저장 디렉토리.
     *
     * webapp/upload/team-board
     */
    private static File getTeamBoardUploadDirectory(HttpServletRequest request) {
        File uploadRoot = getUploadRootDirectory(request);
        File teamBoardDir = new File(uploadRoot, TEAM_BOARD_DIR);

        if (!teamBoardDir.exists()) {
            teamBoardDir.mkdirs();
        }

        return teamBoardDir;
    }

    /**
     * DB 저장 경로 정규화.
     *
     * 허용:
     * - team-board/uuid.png
     * - uuid.png
     *
     * uuid.png만 들어온 경우에도 team-board/uuid.png로 보정한다.
     */
    private static String normalizeStoredPath(String storedPath) {
        if (!hasText(storedPath)) {
            return "";
        }

        String path = storedPath.trim().replace("\\", "/");

        // 경로 조작 방지
        if (path.contains("..") || path.startsWith("/")) {
            return "";
        }

        if (path.startsWith(TEAM_BOARD_DIR + "/")) {
            return path;
        }

        return TEAM_BOARD_DIR + "/" + path;
    }

    /**
     * 확장자 추출.
     */
    private static String getExtension(String filename) {
        if (!hasText(filename)) {
            return "";
        }

        int index = filename.lastIndexOf(".");

        if (index < 0 || index == filename.length() - 1) {
            return "";
        }

        return filename.substring(index + 1).toLowerCase();
    }

    /**
     * 허용 이미지 확장자.
     */
    private static boolean isAllowedImageExtension(String extension) {
        return "jpg".equals(extension)
                || "jpeg".equals(extension)
                || "png".equals(extension);
    }

    /**
     * Part에서 원본 파일명 추출.
     */
    private static String getSubmittedFileName(Part part) {
        if (part == null) {
            return "";
        }

        String filename = part.getSubmittedFileName();

        if (!hasText(filename)) {
            return "";
        }

        filename = filename.replace("\\", "/");

        int index = filename.lastIndexOf("/");

        if (index >= 0) {
            filename = filename.substring(index + 1);
        }

        return filename;
    }

    private static String getArrayValue(String[] array, int index) {
        if (array == null || index < 0 || index >= array.length) {
            return null;
        }

        return array[index];
    }

    private static boolean hasText(String value) {
        return value != null && value.trim().length() > 0;
    }
}