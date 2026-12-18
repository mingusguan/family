import { common } from '@kit.AbilityKit';
import { http } from '@kit.NetworkKit';
import {
  Family,
  FamilyCreateRequest,
  FamilyRecipe,
  FamilyRecipeDetail,
  FamilyRecipeIngredient,
  FamilyRecipeSaveRequest,
  FamilyRecipeStep,
  PageData
} from '../model/Models';
import { ApiClient } from '../service/ApiClient';

@Component
export struct RecipePanel {
  @State private recipes: FamilyRecipe[] = [];
  @State private selectedRecipe: FamilyRecipeDetail | undefined = undefined;
  @State private editing: boolean = false;
  @State private editingId: number = 0;
  @State private familyId: number = 0;
  @State private loading: boolean = true;
  @State private saving: boolean = false;
  @State private errorMessage: string = '';
  @State private title: string = '';
  @State private summary: string = '';
  @State private sourceUrl: string = '';
  @State private sourceAuthor: string = '';
  @State private personalNote: string = '';
  @State private ingredientsText: string = '';
  @State private stepsText: string = '';
  @State private shareWithFamily: boolean = true;

  aboutToAppear(): void {
    this.loadRecipes();
  }

  private async ensureFamily(): Promise<number> {
    let families = await ApiClient.request<Family[]>(
      '/api/v1/app/families',
      http.RequestMethod.GET
    );
    if (families.length === 0) {
      const request: FamilyCreateRequest = {
        name: '我的家庭'
      };
      const family = await ApiClient.request<Family>(
        '/api/v1/app/families',
        http.RequestMethod.POST,
        request
      );
      families = [family];
    }
    return families[0].id;
  }

  private async loadRecipes(): Promise<void> {
    this.loading = true;
    this.errorMessage = '';
    try {
      this.familyId = await this.ensureFamily();
      const page = await ApiClient.request<PageData<FamilyRecipe>>(
        `/api/v1/app/family-recipes?familyId=${this.familyId}&pageNum=1&pageSize=50`,
        http.RequestMethod.GET
      );
      this.recipes = page.list || [];
    } catch (error) {
      this.errorMessage = (error as Error).message || '加载家庭食谱失败';
    } finally {
      this.loading = false;
    }
  }

  private startCreate(): void {
    this.editing = true;
    this.editingId = 0;
    this.selectedRecipe = undefined;
    this.title = '';
    this.summary = '';
    this.sourceUrl = '';
    this.sourceAuthor = '';
    this.personalNote = '';
    this.ingredientsText = '';
    this.stepsText = '';
    this.shareWithFamily = true;
    this.errorMessage = '';
  }

  private startEdit(): void {
    if (!this.selectedRecipe || !this.selectedRecipe.editable) {
      return;
    }
    const recipe = this.selectedRecipe;
    this.editing = true;
    this.editingId = recipe.id;
    this.title = recipe.title;
    this.summary = recipe.summary || '';
    this.sourceUrl = recipe.sourceUrl || '';
    this.sourceAuthor = recipe.sourceAuthor || '';
    this.personalNote = recipe.personalNote || '';
    this.shareWithFamily = recipe.visibility !== 'PRIVATE';
    this.ingredientsText = recipe.ingredients.map((item: FamilyRecipeIngredient) => {
      return item.amount ? `${item.name} | ${item.amount}` : item.name;
    }).join('\n');
    this.stepsText = recipe.steps.map((item: FamilyRecipeStep) => item.content).join('\n');
    this.errorMessage = '';
  }

  private parseIngredients(): FamilyRecipeIngredient[] {
    const result: FamilyRecipeIngredient[] = [];
    this.ingredientsText.split('\n').forEach((line: string) => {
      const normalized = line.trim();
      if (normalized.length === 0) {
        return;
      }
      const parts = normalized.split('|');
      result.push({
        name: parts[0].trim(),
        amount: parts.length > 1 ? parts[1].trim() : ''
      });
    });
    return result;
  }

  private parseSteps(): FamilyRecipeStep[] {
    const result: FamilyRecipeStep[] = [];
    this.stepsText.split('\n').forEach((line: string) => {
      const normalized = line.trim();
      if (normalized.length > 0) {
        result.push({ content: normalized });
      }
    });
    return result;
  }

  private async saveRecipe(): Promise<void> {
    if (this.title.trim().length === 0) {
      this.errorMessage = '请填写食谱标题';
      return;
    }
    if (this.saving) {
      return;
    }
    this.saving = true;
    this.errorMessage = '';
    const request: FamilyRecipeSaveRequest = {
      familyId: this.familyId,
      title: this.title.trim(),
      summary: this.summary.trim(),
      sourceUrl: this.sourceUrl.trim(),
      sourceAuthor: this.sourceAuthor.trim(),
      personalNote: this.personalNote.trim(),
      ingredients: this.parseIngredients(),
      steps: this.parseSteps(),
      visibility: this.shareWithFamily ? 'FAMILY' : 'PRIVATE'
    };
    try {
      if (this.editingId > 0) {
        await ApiClient.request<FamilyRecipeDetail>(
          `/api/v1/app/family-recipes/${this.editingId}`,
          http.RequestMethod.PUT,
          request
        );
      } else {
        await ApiClient.request<FamilyRecipeDetail>(
          '/api/v1/app/family-recipes',
          http.RequestMethod.POST,
          request
        );
      }
      this.editing = false;
      this.editingId = 0;
      await this.loadRecipes();
    } catch (error) {
      this.errorMessage = (error as Error).message || '保存食谱失败';
    } finally {
      this.saving = false;
    }
  }

  private async openRecipe(id: number): Promise<void> {
    this.errorMessage = '';
    try {
      this.selectedRecipe = await ApiClient.request<FamilyRecipeDetail>(
        `/api/v1/app/family-recipes/${id}`,
        http.RequestMethod.GET
      );
    } catch (error) {
      this.errorMessage = (error as Error).message || '加载食谱详情失败';
    }
  }

  private async deleteRecipe(): Promise<void> {
    if (!this.selectedRecipe || !this.selectedRecipe.editable) {
      return;
    }
    try {
      await ApiClient.request<void>(
        `/api/v1/app/family-recipes/${this.selectedRecipe.id}`,
        http.RequestMethod.DELETE
      );
      this.selectedRecipe = undefined;
      await this.loadRecipes();
    } catch (error) {
      this.errorMessage = (error as Error).message || '删除食谱失败';
    }
  }

  private openSource(url: string): void {
    const context = this.getUIContext().getHostContext() as common.UIAbilityContext;
    context.openLink(url).catch(() => {
      this.errorMessage = '无法打开原平台链接';
    });
  }

  @Builder
  private editorView() {
    Scroll() {
      Column({ space: 14 }) {
        Row() {
          Button('取消')
            .backgroundColor(Color.Transparent)
            .fontColor($r('app.color.primary'))
            .onClick(() => {
              this.editing = false;
              this.errorMessage = '';
            })
          Text(this.editingId > 0 ? '编辑食谱' : '记下想做的菜')
            .fontSize(22)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.text_primary'))
            .margin({ left: 8 })
          Blank()
        }
        .width('100%')

        TextInput({ placeholder: '食谱名称', text: this.title })
          .height(50)
          .onChange((value: string) => {
            this.title = value;
          })
        TextArea({ placeholder: '一句话介绍这道菜', text: this.summary })
          .height(88)
          .onChange((value: string) => {
            this.summary = value;
          })

        Text('来源链接（可选）')
          .width('100%')
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
        TextArea({ placeholder: '粘贴抖音或小红书分享内容，也可以只写自己的菜', text: this.sourceUrl })
          .height(92)
          .onChange((value: string) => {
            this.sourceUrl = value;
          })
        TextInput({ placeholder: '原作者（可选）', text: this.sourceAuthor })
          .height(48)
          .onChange((value: string) => {
            this.sourceAuthor = value;
          })

        Text('食材（每行一项，可用“食材 | 用量”）')
          .width('100%')
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
        TextArea({ placeholder: '番茄 | 2个\n鸡蛋 | 3个', text: this.ingredientsText })
          .height(140)
          .onChange((value: string) => {
            this.ingredientsText = value;
          })

        Text('步骤（每行一步）')
          .width('100%')
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
        TextArea({ placeholder: '番茄切块\n鸡蛋打散后炒熟', text: this.stepsText })
          .height(160)
          .onChange((value: string) => {
            this.stepsText = value;
          })

        TextArea({ placeholder: '自己做过之后的备注、口味调整', text: this.personalNote })
          .height(100)
          .onChange((value: string) => {
            this.personalNote = value;
          })

        Row() {
          Column({ space: 3 }) {
            Text('分享给家庭成员')
              .fontSize(16)
              .fontColor($r('app.color.text_primary'))
            Text('关闭后只有自己能看到')
              .fontSize(13)
              .fontColor($r('app.color.text_secondary'))
          }
          .alignItems(HorizontalAlign.Start)
          Blank()
          Toggle({ type: ToggleType.Switch, isOn: this.shareWithFamily })
            .onChange((isOn: boolean) => {
              this.shareWithFamily = isOn;
            })
        }
        .width('100%')

        if (this.errorMessage.length > 0) {
          Text(this.errorMessage)
            .width('100%')
            .fontSize(14)
            .fontColor($r('app.color.danger'))
        }

        Button(this.saving ? '正在保存…' : '保存食谱')
          .width('100%')
          .height(54)
          .enabled(!this.saving)
          .onClick(() => {
            this.saveRecipe();
          })
      }
      .width('100%')
      .padding({ left: 20, right: 20, bottom: 32 })
    }
    .layoutWeight(1)
  }

  @Builder
  private detailView(recipe: FamilyRecipeDetail) {
    Scroll() {
      Column({ space: 16 }) {
        Row() {
          Button('返回')
            .backgroundColor(Color.Transparent)
            .fontColor($r('app.color.primary'))
            .onClick(() => {
              this.selectedRecipe = undefined;
              this.errorMessage = '';
            })
          Blank()
          if (recipe.editable) {
            Button('编辑')
              .backgroundColor(Color.Transparent)
              .fontColor($r('app.color.primary'))
              .onClick(() => {
                this.startEdit();
              })
            Button('删除')
              .backgroundColor(Color.Transparent)
              .fontColor($r('app.color.danger'))
              .onClick(() => {
                this.getUIContext().showAlertDialog({
                  title: '删除这道食谱？',
                  message: '删除后家庭成员将无法再查看。',
                  primaryButton: {
                    value: '取消',
                    action: () => {}
                  },
                  secondaryButton: {
                    value: '删除',
                    fontColor: $r('app.color.danger'),
                    action: () => {
                      this.deleteRecipe();
                    }
                  }
                });
              })
          }
        }
        .width('100%')

        Text(recipe.title)
          .width('100%')
          .fontSize(28)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
        if (recipe.summary && recipe.summary.length > 0) {
          Text(recipe.summary)
            .width('100%')
            .fontSize(16)
            .lineHeight(24)
            .fontColor($r('app.color.text_secondary'))
        }
        Row({ space: 10 }) {
          if (recipe.sourcePlatformLabel) {
            Text(recipe.sourcePlatformLabel)
              .fontSize(13)
              .fontColor($r('app.color.primary'))
              .padding({ left: 10, right: 10, top: 5, bottom: 5 })
              .backgroundColor('#FFE8EE')
              .borderRadius(14)
          }
          if (recipe.visibilityLabel) {
            Text(recipe.visibilityLabel)
              .fontSize(13)
              .fontColor($r('app.color.text_secondary'))
              .padding({ left: 10, right: 10, top: 5, bottom: 5 })
              .backgroundColor('#F1E8F7')
              .borderRadius(14)
          }
        }
        .width('100%')

        if (recipe.sourceUrl && recipe.sourceUrl.length > 0) {
          Column({ space: 8 }) {
            Text('原平台来源')
              .width('100%')
              .fontSize(17)
              .fontWeight(FontWeight.Bold)
            Text('这里保存的是来源链接，不在家庭存储中转载原视频。')
              .width('100%')
              .fontSize(14)
              .fontColor($r('app.color.text_secondary'))
            Button('在原平台打开')
              .onClick(() => {
                this.openSource(recipe.sourceUrl || '');
              })
          }
          .width('100%')
          .padding(16)
          .backgroundColor($r('app.color.surface'))
          .borderRadius($r('app.float.card_radius'))
          .alignItems(HorizontalAlign.Start)
        }

        if (recipe.ingredients.length > 0) {
          Column({ space: 8 }) {
            Text('食材')
              .width('100%')
              .fontSize(20)
              .fontWeight(FontWeight.Bold)
            ForEach(recipe.ingredients, (item: FamilyRecipeIngredient, index: number) => {
              Row() {
                Text(item.name)
                  .fontSize(16)
                  .fontColor($r('app.color.text_primary'))
                Blank()
                Text(item.amount || '')
                  .fontSize(15)
                  .fontColor($r('app.color.text_secondary'))
              }
              .width('100%')
            })
          }
          .width('100%')
          .padding(16)
          .backgroundColor($r('app.color.surface'))
          .borderRadius($r('app.float.card_radius'))
        }

        if (recipe.steps.length > 0) {
          Column({ space: 12 }) {
            Text('做法')
              .width('100%')
              .fontSize(20)
              .fontWeight(FontWeight.Bold)
            ForEach(recipe.steps, (item: FamilyRecipeStep, index: number) => {
              Row({ space: 12 }) {
                Text(`${index + 1}`)
                  .width(28)
                  .height(28)
                  .textAlign(TextAlign.Center)
                  .fontSize(14)
                  .fontWeight(FontWeight.Bold)
                  .fontColor($r('app.color.surface'))
                  .backgroundColor($r('app.color.primary'))
                  .borderRadius(14)
                Text(item.content)
                  .layoutWeight(1)
                  .fontSize(16)
                  .lineHeight(24)
              }
              .width('100%')
              .alignItems(VerticalAlign.Top)
            })
          }
          .width('100%')
          .padding(16)
          .backgroundColor($r('app.color.surface'))
          .borderRadius($r('app.float.card_radius'))
        }

        if (recipe.personalNote && recipe.personalNote.length > 0) {
          Column({ space: 8 }) {
            Text('家里的备注')
              .width('100%')
              .fontSize(20)
              .fontWeight(FontWeight.Bold)
            Text(recipe.personalNote)
              .width('100%')
              .fontSize(16)
              .lineHeight(24)
          }
          .width('100%')
          .padding(16)
          .backgroundColor('#FFF1BF')
          .borderRadius($r('app.float.card_radius'))
        }

        if (this.errorMessage.length > 0) {
          Text(this.errorMessage)
            .width('100%')
            .fontColor($r('app.color.danger'))
        }
      }
      .width('100%')
      .padding({ left: 20, right: 20, bottom: 32 })
    }
    .layoutWeight(1)
  }

  build() {
    Column() {
      if (this.editing) {
        this.editorView()
      } else if (this.selectedRecipe) {
        this.detailView(this.selectedRecipe)
      } else {
        Column() {
          Row() {
            Column({ space: 3 }) {
              Text('家庭食谱')
                .fontSize(28)
                .fontWeight(FontWeight.Bold)
                .fontColor($r('app.color.text_primary'))
              Text('把想做的菜和家里的味道留在一起')
                .fontSize(14)
                .fontColor($r('app.color.text_secondary'))
            }
            .alignItems(HorizontalAlign.Start)
            Blank()
            Button('记一道')
              .onClick(() => {
                this.startCreate();
              })
          }
          .width('100%')
          .padding({ left: 20, right: 20, top: 18, bottom: 12 })

          if (this.loading) {
            Text('正在加载…')
              .margin(30)
          } else if (this.errorMessage.length > 0) {
            Column({ space: 10 }) {
              Text(this.errorMessage)
                .fontColor($r('app.color.danger'))
              Button('重试')
                .onClick(() => {
                  this.loadRecipes();
                })
            }
            .margin(30)
          } else if (this.recipes.length === 0) {
            Column({ space: 12 }) {
              Text('还没有家庭食谱')
                .fontSize(20)
                .fontWeight(FontWeight.Bold)
              Text('看到想做的菜，复制分享内容保存进来')
                .fontSize(15)
                .fontColor($r('app.color.text_secondary'))
              Button('记下第一道')
                .onClick(() => {
                  this.startCreate();
                })
            }
            .layoutWeight(1)
            .justifyContent(FlexAlign.Center)
          } else {
            List({ space: 14 }) {
              ForEach(this.recipes, (recipe: FamilyRecipe) => {
                ListItem() {
                  Column({ space: 8 }) {
                    Row({ space: 8 }) {
                      Text(recipe.sourcePlatformLabel || '家庭食谱')
                        .fontSize(13)
                        .fontColor($r('app.color.primary'))
                        .padding({ left: 9, right: 9, top: 4, bottom: 4 })
                        .backgroundColor('#FFE8EE')
                        .borderRadius(12)
                      if (recipe.visibilityLabel) {
                        Text(recipe.visibilityLabel)
                          .fontSize(13)
                          .fontColor($r('app.color.text_secondary'))
                      }
                      Blank()
                      if (recipe.editable) {
                        Text('我整理的')
                          .fontSize(13)
                          .fontColor($r('app.color.text_secondary'))
                      }
                    }
                    .width('100%')
                    Text(recipe.title)
                      .width('100%')
                      .fontSize(20)
                      .fontWeight(FontWeight.Bold)
                      .fontColor($r('app.color.text_primary'))
                    if (recipe.summary && recipe.summary.length > 0) {
                      Text(recipe.summary)
                        .width('100%')
                        .maxLines(2)
                        .fontSize(15)
                        .lineHeight(22)
                        .fontColor($r('app.color.text_secondary'))
                        .textOverflow({ overflow: TextOverflow.Ellipsis })
                    }
                  }
                  .width('100%')
                  .padding(16)
                  .alignItems(HorizontalAlign.Start)
                  .backgroundColor($r('app.color.surface'))
                  .borderRadius($r('app.float.card_radius'))
                  .border({ width: 2, color: '#F2DFD0' })
                  .onClick(() => {
                    this.openRecipe(recipe.id);
                  })
                }
              }, (recipe: FamilyRecipe) => `${recipe.id}-${recipe.version}`)
            }
            .width('100%')
            .layoutWeight(1)
            .padding({ left: 20, right: 20, bottom: 20 })
          }
        }
        .width('100%')
        .layoutWeight(1)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.page_background'))
  }
}
