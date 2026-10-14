import router from '@ohos.router'
@Styles function theStyle(){
  .width(40)
  .height(40)
}
@Component
export struct foot{
    build(){
      Row(){
          Image($r('app.media.home'))
            .theStyle()
            .onClick(()=>{
              router.pushUrl({
                url:"pages/theMainPage"
              })
            })
          Image($r('app.media.searchUi'))
            .theStyle()
            .onClick(()=>{
              router.pushUrl({
                url : "pages/SearchPage"
              })
            })
          Image($r('app.media.message'))
            .theStyle()
            .onClick(()=>{
              router.pushUrl({
                url : "pages/Information"
              })
            })
          Image($r('app.media.user'))
            .theStyle()
            .onClick(()=>{
              router.pushUrl({
                url :'pages/MyInfo'
              })
            })
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween)
    }
}