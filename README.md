# odin_prism
Hello, and welcome to my humble bindings of an accessibility library. This is a set of Odin bindings for the Prism screen reader library.

## What you need
I presume you have Odin already set up, and hopefully you have Git as well. The best way to use this is to use git subtree on this repo in your project in which you'd like to implement Prism. Next, follow the below link to the main Prism repository, and go to the latest release to get the pre-compiled binaries you'll need. You can either get the OS you want specifically, or get the SDK, and have all the binaries in one place. You may optionally build them yourself.

https://github.com/ethindp/prism

Once that's done, put the headers and necessary libs in this folder, and have fun.

## Limitations
It is worth Noting that these bindings only support Windows, Mac, and Linux as of the time of this writing. I do intend to support the other targets when I can.

## Thanks
Thanks to Ethindp for putting the initial library together.
I'd also like to thank karl-zylinski for the bindings generator used to get this project started. Things would have been a lot mor tedious without it. You can find it at:

https://github.com/karl-zylinski/odin-c-bindgen

Cross-platform accessibility is still very much in its infancy, so any additional contribution is welcome.

## License
For ease of licensing, these bindings share the same license as the original in the form of the Mozilla Public License (MPL) 2.0. The full text of said license can be found in the license file.