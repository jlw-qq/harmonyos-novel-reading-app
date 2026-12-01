import preferences from '@ohos.data.preferences'
import { Context } from '@kit.AbilityKit'

export class UserInfo {
  id: number = 0
  username: string = ''
  nickname: string = ''
  avatar: string = ''
  token: string = ''
}

export class ReadingProgress {
  chapterId: number = 0
  scrollPosition: number = 0
  pageNo: number = 1
  readingMode: number = 0
}

class PreferencesUtil {
  async saveToken(context: Context, token: string): Promise<void> {
    try {
      let prefs = await preferences.getPreferences(context, 'app_prefs')
      await prefs.put('token', token)
      await prefs.flush()
    } catch (err) {
      console.error('保存Token失败:' + err)
    }
  }

  async getToken(context: Context): Promise<string> {
    try {
      let prefs = await preferences.getPreferences(context, 'app_prefs')
      return await prefs.get('token', '') as string
    } catch (err) {
      console.error('获取Token失败:' + err)
      return ''
    }
  }

  async saveUserId(context: Context, id: number): Promise<void> {
    try {
      let prefs = await preferences.getPreferences(context, 'app_prefs')
      await prefs.put('userId', id)
      await prefs.flush()
    } catch (err) {
      console.error('保存userId失败:' + err)
    }
  }

  async getUserId(context: Context): Promise<number> {
    try {
      let prefs = await preferences.getPreferences(context, 'app_prefs')
      return await prefs.get('userId', 0) as number
    } catch (err) {
      console.error('获取userId失败:' + err)
      return 0
    }
  }

  async saveUserInfo(context: Context, userInfo: object): Promise<void> {
    try {
      let prefs = await preferences.getPreferences(context, 'app_prefs')
      await prefs.put('user_info', JSON.stringify(userInfo))
      await prefs.flush()
    } catch (err) {
      console.error('保存用户信息失败:' + err)
    }
  }

  async getUserInfo(context: Context): Promise<object | null> {
    try {
      let prefs = await preferences.getPreferences(context, 'app_prefs')
      let jsonStr = await prefs.get('user_info', '') as string
      if (jsonStr) {
        return JSON.parse(jsonStr)
      }
      return null
    } catch (err) {
      console.error('获取用户信息失败:' + err)
      return null
    }
  }

  async saveReadingProgress(context: Context, bookId: number, chapterId: number, position: number, pageNo?: number, readingMode?: number): Promise<void> {
    try {
      let prefs = await preferences.getPreferences(context, 'reading_progress')
      let progress: Record<string, Object> = {}
      progress['chapterId'] = chapterId
      progress['scrollPosition'] = position
      if (pageNo !== undefined) {
        progress['pageNo'] = pageNo
      }
      if (readingMode !== undefined) {
        progress['readingMode'] = readingMode
      }
      await prefs.put(bookId.toString(), JSON.stringify(progress))
      await prefs.flush()
    } catch (err) {
      console.error('保存阅读进度失败:' + err)
    }
  }

  async getReadingProgress(context: Context, bookId: number): Promise<ReadingProgress> {
    try {
      let prefs = await preferences.getPreferences(context, 'reading_progress')
      let val = await prefs.get(bookId.toString(), '') as string
      if (val) {
        let result = new ReadingProgress()
        if (val.startsWith('{')) {
          let parsed = JSON.parse(val) as Record<string, Object>
          result.chapterId = parsed['chapterId'] as number || 0
          result.scrollPosition = parsed['scrollPosition'] as number || 0
          result.pageNo = parsed['pageNo'] as number || 1
          result.readingMode = parsed['readingMode'] as number || 0
        } else {
          result.chapterId = parseInt(val, 10) || 0
          result.scrollPosition = 0
          result.pageNo = 1
          result.readingMode = 0
        }
        return result
      }
      return new ReadingProgress()
    } catch (err) {
      console.error('获取阅读进度失败:' + err)
      return new ReadingProgress()
    }
  }

  async saveAdminInfo(context: Context, info: object): Promise<void> {
    try {
      let prefs = await preferences.getPreferences(context, 'admin_prefs')
      await prefs.put('admin_info', JSON.stringify(info))
      await prefs.flush()
    } catch (err) {
      console.error('保存管理员信息失败:' + err)
    }
  }

  async getAdminInfo(context: Context): Promise<object | null> {
    try {
      let prefs = await preferences.getPreferences(context, 'admin_prefs')
      let jsonStr = await prefs.get('admin_info', '') as string
      if (jsonStr) {
        return JSON.parse(jsonStr)
      }
      return null
    } catch (err) {
      console.error('获取管理员信息失败:' + err)
      return null
    }
  }

  async removeAdminInfo(context: Context): Promise<void> {
    try {
      let prefs = await preferences.getPreferences(context, 'admin_prefs')
      await prefs.delete('admin_info')
      await prefs.flush()
    } catch (err) {
      console.error('删除管理员信息失败:' + err)
    }
  }

  async clearAll(context: Context): Promise<void> {
    try {
      let prefs = await preferences.getPreferences(context, 'app_prefs')
      await prefs.clear()
      await prefs.flush()
    } catch (err) {
      console.error('清除失败:' + err)
    }
  }
}

const preferencesUtil = new PreferencesUtil()
export default preferencesUtil as PreferencesUtil
