export interface ApiEnvelope<T> {
  code: string;
  data: T;
  msg: string;
}

export interface PageData<T> {
  list: T[];
  total: number;
}

export interface LoginRequest {
  username: string;
  password: string;
}

export interface LoginResult {
  accessToken: string;
  refreshToken?: string;
  tokenType: string;
  expiresIn: number;
}

export interface SmsCodeRequest {
  phone: string;
}

export interface SmsChallenge {
  challengeId: string;
  expiresInSeconds: number;
}

export interface SmsLoginRequest {
  phone: string;
  code: string;
  challengeId: string;
}

export interface RegisterRequest {
  username: string;
  nickname: string;
  password: string;
}

export interface Family {
  id: number;
  name: string;
  description?: string;
  coverUrl?: string;
  role?: string;
}

export interface FamilyAlbum {
  id: number;
  familyId: number;
  name: string;
  description?: string;
  coverUrl?: string;
  assetCount?: number;
}

export interface FamilyCreateRequest {
  name: string;
}

export interface FamilyAlbumCreateRequest {
  name: string;
}

export interface UploadedFile {
  name: string;
  url: string;
  previewUrl?: string;
}

export interface AlbumResource {
  mediaType: string;
  url: string;
  originalName: string;
  mimeType?: string;
  fileSize?: number;
}

export interface AlbumMomentCreateRequest {
  familyId: number;
  albumId: number;
  resources: AlbumResource[];
  description?: string;
  capturedAt?: string;
}

export interface MomentDraft {
  id: string;
  imageUri: string;
  caption: string;
  createdAt: number;
}

export interface FamilyRecipeIngredient {
  name: string;
  amount?: string;
}

export interface FamilyRecipeStep {
  content: string;
}

export interface FamilyRecipe {
  id: number;
  familyId: number;
  creatorId: number;
  title: string;
  summary?: string;
  coverUrl?: string;
  sourcePlatform?: string;
  sourcePlatformLabel?: string;
  sourceUrl?: string;
  sourceAuthor?: string;
  personalNote?: string;
  visibility?: string;
  visibilityLabel?: string;
  editable?: boolean;
  version?: number;
  updateTime?: string;
}

export interface FamilyRecipeDetail extends FamilyRecipe {
  ingredients: FamilyRecipeIngredient[];
  steps: FamilyRecipeStep[];
}

export interface FamilyRecipeSaveRequest {
  familyId: number;
  title: string;
  summary?: string;
  coverUrl?: string;
  ingredients: FamilyRecipeIngredient[];
  steps: FamilyRecipeStep[];
  sourcePlatform?: string;
  sourceUrl?: string;
  sourceAuthor?: string;
  personalNote?: string;
  visibility?: string;
}
