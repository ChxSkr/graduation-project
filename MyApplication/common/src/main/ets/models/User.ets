export interface UserInfo {
  id: string;
  name: string;
  studentId: string;
  account?: string;
  userType?: string;
  college: string;
  major: string;
  grade: string;
  title?: string;
  /** 是否辅导员：1-是（教师有效） */
  isCounselor?: number;
  avatar?: string;
  phone: string;
  email: string;
}
