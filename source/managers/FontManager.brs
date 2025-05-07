function CreateFontManager() as object
    this = {}

    this.NunitoRegular = "pkg:/fonts/Nunito-Regular.ttf"
    this.Nunitobold = "pkg:/fonts/Nunito-Bold.ttf"
    this.NunitoSemibold = "pkg:/fonts/Nunito-SemiBold.ttf"
    this.NunitoExtrabold = "pkg:/fonts/Nunito-ExtraBold.ttf"
    this.NunitoLight = "pkg:/fonts/Nunito-Light.ttf"

    this.NunitoExtrabold100 = CreateObject("roSGNode", "Font")
    this.NunitoExtrabold100.uri = this.NunitoExtrabold
    this.NunitoExtrabold100.size = 100

    this.Nunitobold16 = CreateObject("roSGNode", "Font")
    this.Nunitobold16.uri = this.Nunitobold
    this.Nunitobold16.size = 16

    this.Nunitobold20 = CreateObject("roSGNode", "Font")
    this.Nunitobold20.uri = this.Nunitobold
    this.Nunitobold20.size = 20

    this.Nunitobold24 = CreateObject("roSGNode", "Font")
    this.Nunitobold24.uri = this.Nunitobold
    this.Nunitobold24.size = 24

    this.Nunitobold26 = CreateObject("roSGNode", "Font")
    this.Nunitobold26.uri = this.Nunitobold
    this.Nunitobold26.size = 26

    this.Nunitobold30 = CreateObject("roSGNode", "Font")
    this.Nunitobold30.uri = this.Nunitobold
    this.Nunitobold30.size = 30

    this.Nunitobold34 = CreateObject("roSGNode", "Font")
    this.Nunitobold34.uri = this.Nunitobold
    this.Nunitobold34.size = 34

    this.Nunitobold40 = CreateObject("roSGNode", "Font")
    this.Nunitobold40.uri = this.Nunitobold
    this.Nunitobold40.size = 40

    this.Nunitobold60 = CreateObject("roSGNode", "Font")
    this.Nunitobold60.uri = this.Nunitobold
    this.Nunitobold60.size = 60

    this.NunitoSemibold24 = CreateObject("roSGNode", "Font")
    this.NunitoSemibold24.uri = this.NunitoSemibold
    this.NunitoSemibold24.size = 24

    this.NunitoSemibold30 = CreateObject("roSGNode", "Font")
    this.NunitoSemibold30.uri = this.NunitoSemibold
    this.NunitoSemibold30.size = 30

    this.NunitoSemibold36 = CreateObject("roSGNode", "Font")
    this.NunitoSemibold36.uri = this.NunitoSemibold
    this.NunitoSemibold36.size = 36

    this.NunitoLight26 = CreateObject("roSGNode", "Font")
    this.NunitoLight26.uri = this.NunitoLight
    this.NunitoLight26.size = 26

    this.NunitoExtrabold50 = CreateObject("roSGNode", "Font")
    this.NunitoExtrabold50.uri = this.NunitoExtrabold
    this.NunitoExtrabold50.size = 50

    this.NunitoRegular20 = CreateObject("roSGNode", "Font")
    this.NunitoRegular20.uri = this.NunitoRegular
    this.NunitoRegular20.size = 20

    this.NunitoRegular24 = CreateObject("roSGNode", "Font")
    this.NunitoRegular24.uri = this.NunitoRegular
    this.NunitoRegular24.size = 24

    this.NunitoRegular26 = CreateObject("roSGNode", "Font")
    this.NunitoRegular26.uri = this.NunitoRegular
    this.NunitoRegular26.size = 26

    this.NunitoRegular30 = CreateObject("roSGNode", "Font")
    this.NunitoRegular30.uri = this.NunitoRegular
    this.NunitoRegular30.size = 30

    this.NunitoRegular32 = CreateObject("roSGNode", "Font")
    this.NunitoRegular32.uri = this.NunitoRegular
    this.NunitoRegular32.size = 32

    this.NunitoRegular34 = CreateObject("roSGNode", "Font")
    this.NunitoRegular34.uri = this.NunitoRegular
    this.NunitoRegular34.size = 34

    this.NunitoRegular40 = CreateObject("roSGNode", "Font")
    this.NunitoRegular40.uri = this.NunitoRegular
    this.NunitoRegular40.size = 40

    this.NunitoRegular50 = CreateObject("roSGNode", "Font")
    this.NunitoRegular50.uri = this.NunitoRegular
    this.NunitoRegular50.size = 50

    return this
end function
